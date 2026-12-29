# Week 95a: Every Line and Every Step in GDB

This is the second notebook of [Week 95](WEEK095.md), *Health, Damage and the End of a Level*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `game.asm`: the source code

```nasm
;
; FILE: game.asm
;
; DESCRIPTION:
; The whole game, but still without sound.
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
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern printf                                                   ; writes text on the screen
extern Show_Picture                                             ; shows the finished picture
extern Start_Level                                              ; loads a map and begins it
extern Step_Level                                               ; runs the whole level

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
  lea       rcx, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; load the map
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Step_Level                                          ; first one step of the world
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
| 26       | `extern Load_Weapons`                           | `Load_Weapons` is not in this file. The linker finds it in another file. |
| 27       | `extern Next_Picture`                           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 28       | `extern Open_Screen`                            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 29       | `extern printf`                                 | `printf` is not in this file. The linker finds it in a library. |
| 30       | `extern Show_Picture`                           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 31       | `extern Start_Level`                            | `Start_Level` is not in this file. The linker finds it in another file. |
| 32       | `extern Step_Level`                             | `Step_Level` is not in this file. The linker finds it in another file. |
| 34       | `global main`                                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 36       | `KEY_ENTER equ 257`                             | It gives a number a name: `KEY_ENTER` means `257` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 42       | `section .data`                                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 43       | `Title:`                                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 44       | `db "My engine", 0`                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 45       | `File_Base:`                                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 46       | `db "../wads/freedoom2.wad", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 47       | `File_Pictures:`                                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 48       | `db "../wads/otex.wad", 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 49       | `File_Map:`                                     | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 50       | `db "../wads/book.wad", 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 51       | `Name_Of_Map:`                                  | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 52       | `db "MAP01", 0`                                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 53       | `Text_Fault:`                                   | A name for the memory that follows. In the code, `Text_Fault` is the address of its first byte, and `[Text_Fault]` is what lies there. |
| 54       | `db "A WAD file or the map is missing.", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 60       | `section .text`                                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 71       | `main:`                                         | The function `main` begins here. What it does: Plays a map from Ultimate Doom Builder. |
| 72       | `.main_Push_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 73       | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 74       | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 75       | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 76       | `lea r12, [File_Map]`                           | It works out the address of `File_Map` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `cmp ecx, 2`                                    | It compares the number in `ecx` (4 bytes) with the number 2. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 78       | `jb .main_Open`                                 | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Open`. If no, it simply goes on with the next line. |
| 79       | `mov r12, [rdx+8]`                              | It goes to the memory at the address in `rdx` plus 8, reads 8 bytes and copies them into `r12`. The memory keeps its number. The old number in `r12` is gone. No flag changes. |
| 80       | `.main_Open:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Open`. |
| 81       | `lea rcx, [Title]`                              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `call Open_Screen`                              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 83       | `call DisableCursor`                            | It calls the function `DisableCursor`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DisableCursor`. When `DisableCursor` is done, its `ret` comes back to the next line. What `DisableCursor` does: hides the mouse pointer. |
| 84       | `lea rcx, [File_Base]`                          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 85       | `call Add_Wad`                                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 86       | `mov ebx, eax`                                  | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 87       | `lea rcx, [File_Pictures]`                      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `call Add_Wad`                                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 89       | `and ebx, eax`                                  | It keeps the bits of `ebx` where the number in `eax` also has a 1, and sets all others to 0. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 90       | `mov rcx, r12`                                  | It copies the number in `r12` into `rcx`. `r12` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 91       | `call Add_Wad`                                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 92       | `and ebx, eax`                                  | It keeps the bits of `ebx` where the number in `eax` also has a 1, and sets all others to 0. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 93       | `jz .main_Fault`                                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fault`. If no, it simply goes on with the next line. |
| 94       | `call Load_Colors`                              | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 95       | `call Load_Light`                               | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 96       | `call Load_Weapons`                             | It calls the function `Load_Weapons`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Weapons`. When `Load_Weapons` is done, its `ret` comes back to the next line. What `Load_Weapons` does: Loads the pictures of all weapons. |
| 97       | `call Load_Screen`                              | It calls the function `Load_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Screen`. When `Load_Screen` is done, its `ret` comes back to the next line. What `Load_Screen` does: Loads numbers and letters. |
| 98       | `lea rcx, [Name_Of_Map]`                        | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 99       | `call Start_Level`                              | It calls the function `Start_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Level`. When `Start_Level` is done, its `ret` comes back to the next line. What `Start_Level` does: Loads a map and begins it. |
| 100      | `test eax, eax`                                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 101      | `jz .main_Fault`                                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fault`. If no, it simply goes on with the next line. |
| 102      | `.main_Next:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 103      | `call Next_Picture`                             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 104      | `test eax, eax`                                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 105      | `jz .main_Close`                                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 106      | `call Step_Level`                               | It calls the function `Step_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Level`. When `Step_Level` is done, its `ret` comes back to the next line. What `Step_Level` does: Runs the whole level. |
| 107      | `call Draw_Level_Now`                           | It calls the function `Draw_Level_Now`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Level_Now`. When `Draw_Level_Now` is done, its `ret` comes back to the next line. What `Draw_Level_Now` does: Draws the whole level. |
| 108      | `call Show_Picture`                             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 109      | `mov ecx, KEY_ENTER`                            | It puts the number `KEY_ENTER` (that is 257) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 110      | `call IsKeyPressed`                             | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. |
| 111      | `test al, al`                                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 112      | `jz .main_Next`                                 | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 113      | `mov eax, [Health]`                             | It goes to the memory at the place that is called `Health`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 114      | `test eax, eax`                                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 115      | `jz .main_Again`                                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Again`. If no, it simply goes on with the next line. |
| 116      | `cmp dword [Level_Done], 0`                     | It compares the number in memory at the place that is called `Level_Done` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 117      | `je .main_Next`                                 | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 118      | `.main_Again:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Again`. |
| 119      | `lea rcx, [Name_Of_Map]`                        | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 120      | `call Start_Level`                              | It calls the function `Start_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Level`. When `Start_Level` is done, its `ret` comes back to the next line. What `Start_Level` does: Loads a map and begins it. |
| 121      | `jmp .main_Next`                                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 122      | `.main_Fault:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fault`. |
| 123      | `lea rcx, [Text_Fault]`                         | It works out the address of `Text_Fault` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 124      | `call printf`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 125      | `.main_Close:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 126      | `call Close_Screen`                             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 127      | `.main_Pop_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 128      | `xor eax, eax`                                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 129      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 130      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 131      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 132      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `game` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK095
PS> ..\engine\build.ps1 game
Built: game.exe
PS> gdb -q .\game.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff615ae1450 in main ()
(gdb) x/i $rip
=> 0x7ff615ae1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 95 game
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 61, line 73: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff615ae1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff615e735d0     140694906156496        r8  0x64f960           6617440              * rip    0x7ff615ae1451     <main+1>
  rbx 0x7ff615e73490     140694906156176        r9  0x649e38           6594104                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x88c771d70755     150390189786965        cs     0x33               51
  rdx 0x648ce0           6589664                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff615bf8140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff615e73490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff615ae1450` and is now `0x7ff615ae1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 e7 15 f6 7f 00 00`. As a number that is `0x7ff615e73490`.

#### Step 2 of 61, line 74: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff615ae1451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff615e735d0     140694906156496        r8  0x64f960           6617440              * rip    0x7ff615ae1453     <main+3>
  rbx 0x7ff615e73490     140694906156176        r9  0x649e38           6594104                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x88c771d70755     150390189786965        cs     0x33               51
  rdx 0x648ce0           6589664                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff615e73490
0x5ffe88:    0x00007ff615ae10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff615bf8140    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff615ae1451` and is now `0x7ff615ae1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 61, line 75: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff615ae1453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff615e735d0     140694906156496        r8  0x64f960           6617440              * rip    0x7ff615ae1457     <main+7>
  rbx 0x7ff615e73490     140694906156176        r9  0x649e38           6594104                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x88c771d70755     150390189786965        cs     0x33               51
  rdx 0x648ce0           6589664                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff615ae1453` and is now `0x7ff615ae1457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 61, line 76: `lea r12, [File_Map]`

*expect our own map*

```text
(gdb) x/i $rip
=> 0x7ff615ae1457 <main+7>:    lea    r12,[rip+0x119bd3]        # 0x7ff615bfb031 <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0x7ff615e735d0     140694906156496        r8  0x64f960           6617440              * rip    0x7ff615ae145e     <main+14>
  rbx 0x7ff615e73490     140694906156176        r9  0x649e38           6594104                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x88c771d70755     150390189786965        cs     0x33               51
  rdx 0x648ce0           6589664                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff615bfb031` goes into `r12`. This is the address of `File_Map`.
- **Registers:**  `r12` was `0x1` and is now `0x7ff615bfb031`. `rip` was `0x7ff615ae1457` and is now `0x7ff615ae145e`. The instruction is 7 bytes long (`4c 8d 25 d3 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 61, line 77: `cmp ecx, 2`

*was a file named?*

```text
(gdb) x/i $rip
=> 0x7ff615ae145e <main+14>:    cmp    ecx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff615e735d0     140694906156496        r8  0x64f960           6617440              * rip    0x7ff615ae1461     <main+17>
  rbx 0x7ff615e73490     140694906156176        r9  0x649e38           6594104              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x88c771d70755     150390189786965        cs     0x33               51
  rdx 0x648ce0           6589664                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `cmp` compares `ecx`, which holds `1`, with the number `2`. Secretly it subtracts: 1 − 2 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff615ae145e` and is now `0x7ff615ae1461`. The instruction is 3 bytes long (`83 f9 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 61, line 78: `jb .main_Open`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff615ae1461 <main+17>:    jb     0x7ff615ae1467 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x7ff615e735d0     140694906156496        r8  0x64f960           6617440              * rip    0x7ff615ae1467     <main.main_Open>
  rbx 0x7ff615e73490     140694906156176        r9  0x649e38           6594104                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x88c771d70755     150390189786965        cs     0x33               51
  rdx 0x648ce0           6589664                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Open`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff615ae1461` and is now `0x7ff615ae1467`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 61, line 81: `lea rcx, [Title]`

*load the title*

```text
(gdb) x/i $rip
=> 0x7ff615ae1467 <main.main_Open>:    lea    rcx,[rip+0x119b92]        # 0x7ff615bfb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff615e735d0     140694906156496        r8  0x64f960           6617440              * rip    0x7ff615ae146e     <main.main_Open+7>
  rbx 0x7ff615e73490     140694906156176        r9  0x649e38           6594104                eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff615bfb000     140694903566336        r10 0x88c771d70755     150390189786965        cs     0x33               51
  rdx 0x648ce0           6589664                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff615bfb000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff615bfb000`. `rip` was `0x7ff615ae1467` and is now `0x7ff615ae146e`. The instruction is 7 bytes long (`48 8d 0d 92 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 61, line 82: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff615ae146e <main.main_Open+7>:    call   0x7ff615ae37c0 <Open_Screen>
(gdb) nexti
[New Thread 25660.0x1e28]
[New Thread 25660.0x5498]
[New Thread 25660.0x6b1c]
[New Thread 25660.0x60d0]
[Thread 25660.0x60d0 exited with code 0]
[New Thread 25660.0x67d8]
[New Thread 25660.0x4778]
[New Thread 25660.0x4728]
[New Thread 25660.0x5d68]
[Thread 25660.0x5d68 exited with code 0]
[Thread 25660.0x67d8 exited with code 1]
[New Thread 25660.0x3cf8]
[New Thread 25660.0x2750]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff615ae1473     <main.main_Open+12>
  rbx 0x7ff615e73490     140694906156176      * r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff615e735d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff615bfb000` and is now `0x3c`. `rdx` was `0x648ce0` and is now `0x71c18690`. `r8` was `0x64f960` and is now `0xe3830d20`. `r9` was `0x649e38` and is now `0xbeeb8da01859f727`. `r10` was `0x88c771d70755` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff615ae146e` and is now `0x7ff615ae1473`. The instruction is 5 bytes long (`e8 4d 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 61, line 83: `call DisableCursor`

*the mouse turns the player*

```text
(gdb) x/i $rip
=> 0x7ff615ae1473 <main.main_Open+12>:    call   0x7ff615ae166f <DisableCursor>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff615ae1478     <main.main_Open+17>
  rbx 0x7ff615e73490     140694906156176        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `DisableCursor`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff615ae1473` and is now `0x7ff615ae1478`. The instruction is 5 bytes long (`e8 f7 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 61, line 84: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff615ae1478 <main.main_Open+17>:    lea    rcx,[rip+0x119b8b]        # 0x7ff615bfb00a <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff615ae147f     <main.main_Open+24>
  rbx 0x7ff615e73490     140694906156176        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff615bfb00a     140694903566346        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff615bfb00a` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff615bfb00a`. `rip` was `0x7ff615ae1478` and is now `0x7ff615ae147f`. The instruction is 7 bytes long (`48 8d 0d 8b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 61, line 85: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff615ae147f <main.main_Open+24>:    call   0x7ff615ae4a7c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae1484     <main.main_Open+29>
  rbx 0x7ff615e73490     140694906156176      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xccf8461          214926433            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff615bfb00a` and is now `0xccf8461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff615ae147f` and is now `0x7ff615ae1484`. The instruction is 5 bytes long (`e8 f8 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 61, line 86: `mov ebx, eax`

*keep if it worked*

```text
(gdb) x/i $rip
=> 0x7ff615ae1484 <main.main_Open+29>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae1486     <main.main_Open+31>
* rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0xccf8461          214926433              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `1`. Before, `ebx` held `0x15e73490`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff615e73490` and is now `0x1`. `rip` was `0x7ff615ae1484` and is now `0x7ff615ae1486`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 61, line 87: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff615ae1486 <main.main_Open+31>:    lea    rcx,[rip+0x119b93]        # 0x7ff615bfb020 <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae148d     <main.main_Open+38>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff615bfb020     140694903566368        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff615bfb020` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xccf8461` and is now `0x7ff615bfb020`. `rip` was `0x7ff615ae1486` and is now `0x7ff615ae148d`. The instruction is 7 bytes long (`48 8d 0d 93 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 61, line 88: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff615ae148d <main.main_Open+38>:    call   0x7ff615ae4a7c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae1492     <main.main_Open+43>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x11142914         286533908              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff615bfb020` and is now `0x11142914`. `rip` was `0x7ff615ae148d` and is now `0x7ff615ae1492`. The instruction is 5 bytes long (`e8 ea 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 61, line 89: `and ebx, eax`

*both must work*

```text
(gdb) x/i $rip
=> 0x7ff615ae1492 <main.main_Open+43>:    and    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae1494     <main.main_Open+45>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x11142914         286533908              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff615ae1492` and is now `0x7ff615ae1494`. The instruction is 2 bytes long (`21 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 61, line 90: `mov rcx, r12`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff615ae1494 <main.main_Open+45>:    mov    rcx,r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae1497     <main.main_Open+48>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff615bfb031     140694903566385        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It copies 8 bytes from `r12` into `rcx`. The number is `0x7ff615bfb031`. Before, `rcx` held `0x11142914`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x11142914` and is now `0x7ff615bfb031`. `rip` was `0x7ff615ae1494` and is now `0x7ff615ae1497`. The instruction is 3 bytes long (`4c 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 61, line 91: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x7ff615ae1497 <main.main_Open+48>:    call   0x7ff615ae4a7c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae149c     <main.main_Open+53>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x9727f58          158498648            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff615bfb031` and is now `0x9727f58`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x7ff615ae1497` and is now `0x7ff615ae149c`. The instruction is 5 bytes long (`e8 e0 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 61, line 92: `and ebx, eax`

*all three must work*

```text
(gdb) x/i $rip
=> 0x7ff615ae149c <main.main_Open+53>:    and    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae149e     <main.main_Open+55>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x9727f58          158498648              r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff615ae149c` and is now `0x7ff615ae149e`. The instruction is 2 bytes long (`21 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 61, line 93: `jz .main_Fault`

*branch if one didn't*

```text
(gdb) x/i $rip
=> 0x7ff615ae149e <main.main_Open+55>:    je     0x7ff615ae150b <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae14a0     <main.main_Open+57>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x9727f58          158498648              r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff615ae149e` and is now `0x7ff615ae14a0`. The instruction is 2 bytes long (`74 6b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 61, line 94: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff615ae14a0 <main.main_Open+57>:    call   0x7ff615ae3040 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae14a5     <main.main_Open+62>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xba2816c          195199340              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff615cf0bdc     140694904572892        ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x9727f58` and is now `0x100`. `r10` was `0x5000000000000000` and is now `0xba2816c`. `r11` was `0x0` and is now `0x7ff615cf0bdc`. `rip` was `0x7ff615ae14a0` and is now `0x7ff615ae14a5`. The instruction is 5 bytes long (`e8 9b 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 61, line 95: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x7ff615ae14a5 <main.main_Open+62>:    call   0x7ff615ae2cd0 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x1                1                    * rip    0x7ff615ae14aa     <main.main_Open+67>
  rbx 0x1                1                    * r9  0x5ffd70           6290800                eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0xfefefefefefefeff -72340172838076673     cs     0x33               51
* rdx 0xffffffff         4294967295           * r11 0x8080808080808080 -9187201950435737472   ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Load_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x5`. `rcx` was `0x100` and is now `0x0`. `rdx` was `0x10000` and is now `0xffffffff`. `r8` was `0x7ffffffffffffffc` and is now `0x1`. `r9` was `0x0` and is now `0x5ffd70`. `r10` was `0xba2816c` and is now `0xfefefefefefefeff`. `r11` was `0x7ff615cf0bdc` and is now `0x8080808080808080`. `rip` was `0x7ff615ae14a5` and is now `0x7ff615ae14aa`. The instruction is 5 bytes long (`e8 26 18 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 61, line 96: `call Load_Weapons`

*load the weapons*

```text
(gdb) x/i $rip
=> 0x7ff615ae14aa <main.main_Open+67>:    call   0x7ff615ae51cb <Load_Weapons>
(gdb) nexti
(gdb) info registers
* rax 0x100000000        4294967296           * r8  0xc                12                   * rip    0x7ff615ae14af     <main.main_Open+72>
  rbx 0x1                1                    * r9  0x6c               108                    eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7                7                      cs     0x33               51
* rdx 0x7ff615c13d50     140694903668048      * r11 0x7ff615e666f8     140694906103544        ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Load_Weapons`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x100000000`. `rcx` was `0x0` and is now `0x3`. `rdx` was `0xffffffff` and is now `0x7ff615c13d50`. `r8` was `0x1` and is now `0xc`. `r9` was `0x5ffd70` and is now `0x6c`. `r10` was `0xfefefefefefefeff` and is now `0x7`. `r11` was `0x8080808080808080` and is now `0x7ff615e666f8`. `rip` was `0x7ff615ae14aa` and is now `0x7ff615ae14af`. The instruction is 5 bytes long (`e8 1c 3d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 61, line 97: `call Load_Screen`

*load numbers and letters*

```text
(gdb) x/i $rip
=> 0x7ff615ae14af <main.main_Open+72>:    call   0x7ff615ae2690 <Load_Screen>
(gdb) nexti
(gdb) info registers
* rax 0x53               83                   * r8  0x55               85                   * rip    0x7ff615ae14b4     <main.main_Open+77>
  rbx 0x1                1                    * r9  0x7                7                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                    * r10 0x7ff615cf0abc     140694904572604        cs     0x33               51
  rdx 0x7ff615c13d50     140694903668048      * r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Load_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x100000000` and is now `0x53`. `r8` was `0xc` and is now `0x55`. `r9` was `0x6c` and is now `0x7`. `r10` was `0x7` and is now `0x7ff615cf0abc`. `r11` was `0x7ff615e666f8` and is now `0x5ffc20`. `rip` was `0x7ff615ae14af` and is now `0x7ff615ae14b4`. The instruction is 5 bytes long (`e8 dc 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 61, line 98: `lea rcx, [Name_Of_Map]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff615ae14b4 <main.main_Open+77>:    lea    rcx,[rip+0x119b87]        # 0x7ff615bfb042 <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x53               83                     r8  0x55               85                   * rip    0x7ff615ae14bb     <main.main_Open+84>
  rbx 0x1                1                      r9  0x7                7                      eflags 0x206              [ PF IF ]
* rcx 0x7ff615bfb042     140694903566402        r10 0x7ff615cf0abc     140694904572604        cs     0x33               51
  rdx 0x7ff615c13d50     140694903668048        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff615bfb042` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x3` and is now `0x7ff615bfb042`. `rip` was `0x7ff615ae14b4` and is now `0x7ff615ae14bb`. The instruction is 7 bytes long (`48 8d 0d 87 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 61, line 99: `call Start_Level`

*load the map*

```text
(gdb) x/i $rip
=> 0x7ff615ae14bb <main.main_Open+84>:    call   0x7ff615ae2c63 <Start_Level>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0xffffffff         4294967295           * rip    0x7ff615ae14c0     <main.main_Open+89>
  rbx 0x1                1                    * r9  0xee               238                  * eflags 0x202              [ IF ]
* rcx 0x9727366          158495590            * r10 0xab3ba60          179550816              cs     0x33               51
* rdx 0x2                2                    * r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Start_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x53` and is now `0x1`. `rcx` was `0x7ff615bfb042` and is now `0x9727366`. `rdx` was `0x7ff615c13d50` and is now `0x2`. `r8` was `0x55` and is now `0xffffffff`. `r9` was `0x7` and is now `0xee`. `r10` was `0x7ff615cf0abc` and is now `0xab3ba60`. `r11` was `0x5ffc20` and is now `0x15`. `rip` was `0x7ff615ae14bb` and is now `0x7ff615ae14c0`. The instruction is 5 bytes long (`e8 a3 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 61, line 100: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff615ae14c0 <main.main_Open+89>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xffffffff         4294967295           * rip    0x7ff615ae14c2     <main.main_Open+91>
  rbx 0x1                1                      r9  0xee               238                    eflags 0x202              [ IF ]
  rcx 0x9727366          158495590              r10 0xab3ba60          179550816              cs     0x33               51
  rdx 0x2                2                      r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff615ae14c0` and is now `0x7ff615ae14c2`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 61, line 101: `jz .main_Fault`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff615ae14c2 <main.main_Open+91>:    je     0x7ff615ae150b <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xffffffff         4294967295           * rip    0x7ff615ae14c4     <main.main_Next>
  rbx 0x1                1                      r9  0xee               238                    eflags 0x202              [ IF ]
  rcx 0x9727366          158495590              r10 0xab3ba60          179550816              cs     0x33               51
  rdx 0x2                2                      r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff615ae14c2` and is now `0x7ff615ae14c4`. The instruction is 2 bytes long (`74 47`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 61, line 103: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff615ae14c4 <main.main_Next>:    call   0x7ff615ae37e5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae14c9     <main.main_Next+5>
  rbx 0x1                1                    * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x9727366` and is now `0x5ffdc0`. `rdx` was `0x2` and is now `0x0`. `r8` was `0xffffffff` and is now `0x7ffffffffffffffc`. `r9` was `0xee` and is now `0x10000`. `r10` was `0xab3ba60` and is now `0x0`. `r11` was `0x15` and is now `0x246`. `rip` was `0x7ff615ae14c4` and is now `0x7ff615ae14c9`. The instruction is 5 bytes long (`e8 1c 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 61, line 104: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff615ae14c9 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae14cb     <main.main_Next+7>
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff615ae14c9` and is now `0x7ff615ae14cb`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 61, line 105: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff615ae14cb <main.main_Next+7>:    je     0x7ff615ae1517 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae14cd     <main.main_Next+9>
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff615ae14cb` and is now `0x7ff615ae14cd`. The instruction is 2 bytes long (`74 4a`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 61, line 106: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff615ae14cd <main.main_Next+9>:    call   0x7ff615ae2bd1 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae14d2     <main.main_Next+14>
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xab3c840          179554368              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff615e6673c     140694906103612      * r11 0xab3a590          179545488              ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xab3c840`. `rdx` was `0x0` and is now `0x7ff615e6673c`. `r11` was `0x246` and is now `0xab3a590`. `rip` was `0x7ff615ae14cd` and is now `0x7ff615ae14d2`. The instruction is 5 bytes long (`e8 ff 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 61, line 107: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff615ae14d2 <main.main_Next+14>:    call   0x7ff615ae2c1f <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff615e6b048     140694906122312      * r8  0x9584670          156780144            * rip    0x7ff615ae14d7     <main.main_Next+19>
  rbx 0x1                1                    * r9  0x9584670          156780144              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x9636000          157507584              cs     0x33               51
* rdx 0x7ff615e6b048     140694906122312      * r11 0x7ff615e666f8     140694906103544        ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff615e6b048`. `rcx` was `0xab3c840` and is now `0xff`. `rdx` was `0x7ff615e6673c` and is now `0x7ff615e6b048`. `r8` was `0x7ffffffffffffffc` and is now `0x9584670`. `r9` was `0x10000` and is now `0x9584670`. `r10` was `0x0` and is now `0x9636000`. `r11` was `0xab3a590` and is now `0x7ff615e666f8`. `rip` was `0x7ff615ae14d2` and is now `0x7ff615ae14d7`. The instruction is 5 bytes long (`e8 48 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 61, line 108: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff615ae14d7 <main.main_Next+19>:    call   0x7ff615ae3824 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff615ae14dc     <main.main_Next+24>
  rbx 0x1                1                    * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x681a60           6822496              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x34e800           3467264                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff615e6b048` and is now `0x1`. `rcx` was `0xff` and is now `0x681a60`. `rdx` was `0x7ff615e6b048` and is now `0x0`. `r8` was `0x9584670` and is now `0x0`. `r9` was `0x9584670` and is now `0x0`. `r10` was `0x9636000` and is now `0xc1f0`. `r11` was `0x7ff615e666f8` and is now `0x34e800`. `rip` was `0x7ff615ae14d7` and is now `0x7ff615ae14dc`. The instruction is 5 bytes long (`e8 48 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 61, line 109: `mov ecx, KEY_ENTER`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff615ae14dc <main.main_Next+24>:    mov    ecx,0x101
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff615ae14e1     <main.main_Next+29>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x101              257                    r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x34e800           3467264                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It puts the number 257 (in hex `0x101`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x681a60`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x681a60` and is now `0x101`. `rip` was `0x7ff615ae14dc` and is now `0x7ff615ae14e1`. The instruction is 5 bytes long (`b9 01 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 61, line 110: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff615ae14e1 <main.main_Next+29>:    call   0x7ff615ae1624 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff615ae14e6     <main.main_Next+34>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                  * r10 0x7ff615bfb094     140694903566484        cs     0x33               51
  rdx 0x0                0                    * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xc1f0` and is now `0x7ff615bfb094`. `r11` was `0x34e800` and is now `0x2`. `rip` was `0x7ff615ae14e1` and is now `0x7ff615ae14e6`. The instruction is 5 bytes long (`e8 3e 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 61, line 111: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff615ae14e6 <main.main_Next+34>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff615ae14e8     <main.main_Next+36>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                    r10 0x7ff615bfb094     140694903566484        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff615ae14e6` and is now `0x7ff615ae14e8`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 61, line 112: `jz .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff615ae14e8 <main.main_Next+36>:    je     0x7ff615ae14c4 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff615ae14c4     <main.main_Next>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                    r10 0x7ff615bfb094     140694903566484        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff615ae14e8` and is now `0x7ff615ae14c4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 61, line 103: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff615ae14c4 <main.main_Next>:    call   0x7ff615ae37e5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff615ae14c9     <main.main_Next+5>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x101              257                  * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x7ff615bfb094` and is now `0x2`. `rip` was `0x7ff615ae14c4` and is now `0x7ff615ae14c9`. The instruction is 5 bytes long (`e8 1c 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 61, line 104: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff615ae14c9 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff615ae14cb     <main.main_Next+7>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                    r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff615ae14c9` and is now `0x7ff615ae14cb`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 61, line 105: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff615ae14cb <main.main_Next+7>:    je     0x7ff615ae1517 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff615ae1517     <main.main_Close>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                    r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff615ae14cb` and is now `0x7ff615ae1517`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 61, line 126: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff615ae1517 <main.main_Close>:    call   0x7ff615ae3832 <Close_Screen>
(gdb) nexti
[Thread 25660.0x2750 exited with code 0]
[Thread 25660.0x3cf8 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae151c     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff615c14aa3     140694903671459        cs     0x33               51
* rdx 0x7ff615c14aa3     140694903671459      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x101` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff615c14aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff615c14aa3`. `r11` was `0x2` and is now `0x246`. `rip` was `0x7ff615ae1517` and is now `0x7ff615ae151c`. The instruction is 5 bytes long (`e8 16 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 61, line 128: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff615ae151c <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae151e     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff615c14aa3     140694903671459        cs     0x33               51
  rdx 0x7ff615c14aa3     140694903671459        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff615ae151c` and is now `0x7ff615ae151e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 61, line 129: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff615ae151e <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae1522     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff615c14aa3     140694903671459        cs     0x33               51
  rdx 0x7ff615c14aa3     140694903671459        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff615e73490
0x5ffe88:    0x00007ff615ae10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff615bf8140    0x00000000005ffedc
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff615ae151e` and is now `0x7ff615ae1522`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 44 of 61, line 130: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff615ae1522 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae1524     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff615c14aa3     140694903671459        cs     0x33               51
  rdx 0x7ff615c14aa3     140694903671459        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff615bf8140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x7ff615bfb031` and is now `0x1`. `rip` was `0x7ff615ae1522` and is now `0x7ff615ae1524`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 61, line 131: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff615ae1524 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae1525     <main.main_Pop_Regi…
* rbx 0x7ff615e73490     140694906156176        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff615c14aa3     140694903671459        cs     0x33               51
  rdx 0x7ff615c14aa3     140694903671459        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff615ae10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff615bf8140    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff615e73490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x1` and is now `0x7ff615e73490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff615ae1524` and is now `0x7ff615ae1525`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 e7 15 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 61, line 132: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff615ae1525 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae10c9     <__tmainCRTStartup+…
  rbx 0x7ff615e73490     140694906156176        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff615c14aa3     140694903671459        cs     0x33               51
  rdx 0x7ff615c14aa3     140694903671459        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x648ce0           6589664                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x648870           6588528                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff615bf8140
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff615ae10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff615ae1525` and is now `0x7ff615ae10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 ae 15 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `CF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x1` is the place of `CF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+17
(gdb) continue
(gdb) set $eflags &= ~0x1
```

#### Step 47 of 61, line 78: `jb .main_Open`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff615ae1461 <main+17>:    jb     0x7ff615ae1467 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x7ff615e735d0     140694906156496        r8  0x72f960           7534944              * rip    0x7ff615ae1463     <main+19>
  rbx 0x7ff615e73490     140694906156176        r9  0x729e38           7511608                eflags 0x296              [ PF AF SF IF ]
  rcx 0x1                1                      r10 0x52234842b8fc     90311489665276         cs     0x33               51
  rdx 0x728ce0           7507168                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x728ce0           7507168                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x728870           7506032                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff615ae1461` and is now `0x7ff615ae1463`. The instruction is 2 bytes long (`72 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 61, line 79: `mov r12, [rdx+8]`

*load its name*

```text
(gdb) x/i $rip
=> 0x7ff615ae1463 <main+19>:    mov    r12,QWORD PTR [rdx+0x8]
(gdb) x/8xb 0x728ce8
0x728ce8:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff615e735d0     140694906156496        r8  0x72f960           7534944              * rip    0x7ff615ae1467     <main.main_Open>
  rbx 0x7ff615e73490     140694906156176        r9  0x729e38           7511608                eflags 0x296              [ PF AF SF IF ]
  rcx 0x1                1                      r10 0x52234842b8fc     90311489665276         cs     0x33               51
  rdx 0x728ce0           7507168                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x728ce0           7507168                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x728870           7506032                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
(gdb) x/8xb 0x728ce8
0x728ce8:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rdx` holds 7507168 (in hex `0x728ce0`). It calculates `rdx+0x8` and gets `0x728ce8`. It copies 8 bytes from the memory at `[rdx+8]` into `r12`. The number is `0`. Before, `r12` held `0x7ff615bfb031`. That old number is gone now. The memory at `[rdx+8]` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7ff615bfb031` and is now `0x0`. `rip` was `0x7ff615ae1463` and is now `0x7ff615ae1467`. The instruction is 4 bytes long (`4c 8b 62 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x728ce8`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+78
(gdb) continue
(gdb) set $eflags |= 0x40
```

#### Step 49 of 61, line 93: `jz .main_Fault`

*branch if one didn't*

```text
(gdb) x/i $rip
=> 0x7ff615ae149e <main.main_Open+55>:    je     0x7ff615ae150b <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae150b     <main.main_Fault>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x242              [ ZF IF ]
  rcx 0x95bc178          157008248              r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x678ce0           6786272                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678870           6785136                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fault`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff615ae149e` and is now `0x7ff615ae150b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 61, line 123: `lea rcx, [Text_Fault]`

*load the text*

```text
(gdb) x/i $rip
=> 0x7ff615ae150b <main.main_Fault>:    lea    rcx,[rip+0x119b36]        # 0x7ff615bfb048 <Text_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae1512     <main.main_Fault+7>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x242              [ ZF IF ]
* rcx 0x7ff615bfb048     140694903566408        r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x678ce0           6786272                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678870           6785136                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff615bfb048` goes into `rcx`. This is the address of `Text_Fault`.
- **Registers:**  `rcx` was `0x95bc178` and is now `0x7ff615bfb048`. `rip` was `0x7ff615ae150b` and is now `0x7ff615ae1512`. The instruction is 7 bytes long (`48 8d 0d 36 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 61, line 124: `call printf`

*say what is wrong*

```text
(gdb) x/i $rip
=> 0x7ff615ae1512 <main.main_Fault+7>:    call   0x7ff615bf9c10 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff615ae1517     <main.main_Close>
  rbx 0x1                1                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x678ce0           6786272                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x678870           6785136                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x22`. `rcx` was `0x7ff615bfb048` and is now `0x5ffda0`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x5000000000000000` and is now `0x1`. `r11` was `0x0` and is now `0x5ffca0`. `rip` was `0x7ff615ae1512` and is now `0x7ff615ae1517`. The instruction is 5 bytes long (`e8 f9 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+152
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 52 of 61, line 112: `jz .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff615ae14e8 <main.main_Next+36>:    je     0x7ff615ae14c4 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff615ae14ea     <main.main_Next+38>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x101              257                    r10 0x7ff615bfb094     140694903566484        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7f8ce0           8359136                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7f8870           8358000                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff615ae14e8` and is now `0x7ff615ae14ea`. The instruction is 2 bytes long (`74 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 61, line 113: `mov eax, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x7ff615ae14ea <main.main_Next+38>:    mov    eax,DWORD PTR [rip+0x11cb60]        # 0x7ff615bfe050 <Health>
(gdb) x/4xb 0x7ff615bfe050
0x7ff615bfe050 <Health>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r8  0x0                0                    * rip    0x7ff615ae14f0     <main.main_Next+44>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x101              257                    r10 0x7ff615bfb094     140694903566484        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7f8ce0           8359136                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7f8870           8358000                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
(gdb) x/4xb 0x7ff615bfe050
0x7ff615bfe050 <Health>:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff615bfe050`. It copies 4 bytes from the memory at `[Health]` into `eax`. The number is 100 (in hex `0x64`). Before, `eax` held `0`. That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x64`. `rip` was `0x7ff615ae14ea` and is now `0x7ff615ae14f0`. The instruction is 6 bytes long (`8b 05 60 cb 11 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff615bfe050`: `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 54 of 61, line 114: `test eax, eax`

*is the player dead?*

```text
(gdb) x/i $rip
=> 0x7ff615ae14f0 <main.main_Next+44>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x0                0                    * rip    0x7ff615ae14f2     <main.main_Next+46>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x101              257                    r10 0x7ff615bfb094     140694903566484        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7f8ce0           8359136                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7f8870           8358000                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `test` looks at `eax`, which holds 100 (in hex `0x64`). It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff615ae14f0` and is now `0x7ff615ae14f2`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 61, line 115: `jz .main_Again`

*branch if so*

```text
(gdb) x/i $rip
=> 0x7ff615ae14f2 <main.main_Next+46>:    je     0x7ff615ae14fd <main.main_Again>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x0                0                    * rip    0x7ff615ae14f4     <main.main_Next+48>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x101              257                    r10 0x7ff615bfb094     140694903566484        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7f8ce0           8359136                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7f8870           8358000                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff615ae14f2` and is now `0x7ff615ae14f4`. The instruction is 2 bytes long (`74 09`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 61, line 116: `cmp dword [Level_Done], 0`

*or is the level finished?*

```text
(gdb) x/i $rip
=> 0x7ff615ae14f4 <main.main_Next+48>:    cmp    DWORD PTR [rip+0x16f53d],0x0        # 0x7ff615c50a38 <Level_Done>
(gdb) x/4xb 0x7ff615c50a38
0x7ff615c50a38 <Level_Done>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x0                0                    * rip    0x7ff615ae14fb     <main.main_Next+55>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                    r10 0x7ff615bfb094     140694903566484        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7f8ce0           8359136                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7f8870           8358000                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
(gdb) x/4xb 0x7ff615c50a38
0x7ff615c50a38 <Level_Done>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff615c50a38`. `cmp` compares the memory at `[Level_Done]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff615ae14f4` and is now `0x7ff615ae14fb`. The instruction is 7 bytes long (`83 3d 3d f5 16 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff615c50a38`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 57 of 61, line 117: `je .main_Next`

*if not, just go on*

```text
(gdb) x/i $rip
=> 0x7ff615ae14fb <main.main_Next+55>:    je     0x7ff615ae14c4 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x0                0                    * rip    0x7ff615ae14c4     <main.main_Next>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x101              257                    r10 0x7ff615bfb094     140694903566484        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x7f8ce0           8359136                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7f8870           8358000                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff615ae14fb` and is now `0x7ff615ae14c4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. We only come there if we turn the jumps before it, too. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+152
(gdb) continue
(gdb) set $eflags ^= 0x40
(gdb) tbreak *main+162
(gdb) continue
(gdb) set $eflags |= 0x40
```

#### Step 58 of 61, line 115: `jz .main_Again`

*branch if so*

```text
(gdb) x/i $rip
=> 0x7ff615ae14f2 <main.main_Next+46>:    je     0x7ff615ae14fd <main.main_Again>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x0                0                    * rip    0x7ff615ae14fd     <main.main_Again>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x242              [ ZF IF ]
  rcx 0x101              257                    r10 0x7ff615bfb094     140694903566484        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x738ce0           7572704                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738870           7571568                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Again`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff615ae14f2` and is now `0x7ff615ae14fd`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 61, line 119: `lea rcx, [Name_Of_Map]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff615ae14fd <main.main_Again>:    lea    rcx,[rip+0x119b3e]        # 0x7ff615bfb042 <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x0                0                    * rip    0x7ff615ae1504     <main.main_Again+7>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x242              [ ZF IF ]
* rcx 0x7ff615bfb042     140694903566402        r10 0x7ff615bfb094     140694903566484        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x738ce0           7572704                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738870           7571568                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff615bfb042` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x101` and is now `0x7ff615bfb042`. `rip` was `0x7ff615ae14fd` and is now `0x7ff615ae1504`. The instruction is 7 bytes long (`48 8d 0d 3e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 61, line 120: `call Start_Level`

*begin it again*

```text
(gdb) x/i $rip
=> 0x7ff615ae1504 <main.main_Again+7>:    call   0x7ff615ae2c63 <Start_Level>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x9000             36864                * rip    0x7ff615ae1509     <main.main_Again+12>
  rbx 0x1                1                    * r9  0x7ff615df9238     140694905655864      * eflags 0x202              [ IF ]
* rcx 0x981f266          159511142            * r10 0xaba0f30          179965744              cs     0x33               51
  rdx 0x0                0                    * r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x738ce0           7572704                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738870           7571568                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** It calls a function that we did not write: `Start_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x64` and is now `0x1`. `rcx` was `0x7ff615bfb042` and is now `0x981f266`. `r8` was `0x0` and is now `0x9000`. `r9` was `0x0` and is now `0x7ff615df9238`. `r10` was `0x7ff615bfb094` and is now `0xaba0f30`. `r11` was `0x2` and is now `0x15`. `rip` was `0x7ff615ae1504` and is now `0x7ff615ae1509`. The instruction is 5 bytes long (`e8 5a 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 61, line 121: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff615ae1509 <main.main_Again+12>:    jmp    0x7ff615ae14c4 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9000             36864                * rip    0x7ff615ae14c4     <main.main_Next>
  rbx 0x1                1                      r9  0x7ff615df9238     140694905655864        eflags 0x202              [ IF ]
  rcx 0x981f266          159511142              r10 0xaba0f30          179965744              cs     0x33               51
  rdx 0x0                0                      r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff615bfb031     140694903566385        ds     0x2b               43
  rdi 0x2d               45                     r13 0x738ce0           7572704                es     0x2b               43
  rbp 0x7ff615e73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738870           7571568                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff615e73490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff615e73490    0x00007ff615ae10c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff615ae1509` and is now `0x7ff615ae14c4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `level.asm`: the source code

```nasm
;
; FILE: level.asm
;
; DESCRIPTION:
; The rules of the game in two calls.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Level_Now                                           ; draws the whole level
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Screen                                              ; loads numbers and letters
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Start_Level                                              ; loads a map and begins it
extern Step_Level                                               ; runs the whole level

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Level", 0                                          ; title of the window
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
; @brief   Plays our map.
;
; @details All rules are in the engine, all places in the map.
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
  call      Load_Light                                          ; build the shader
  call      Load_Weapons                                        ; load the weapons
  call      Load_Screen                                         ; load numbers and letters
  lea       rcx, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; load the map
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Step_Level                                          ; first one step of the world
  call      Draw_Level_Now                                      ; then one picture of it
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
| 18       | `extern Draw_Level_Now`         | `Draw_Level_Now` is not in this file. The linker finds it in another file. |
| 19       | `extern Load_Colors`            | `Load_Colors` is not in this file. The linker finds it in another file. |
| 20       | `extern Load_Light`             | `Load_Light` is not in this file. The linker finds it in another file. |
| 21       | `extern Load_Screen`            | `Load_Screen` is not in this file. The linker finds it in another file. |
| 22       | `extern Load_Weapons`           | `Load_Weapons` is not in this file. The linker finds it in another file. |
| 23       | `extern Next_Picture`           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 24       | `extern Open_Screen`            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 25       | `extern Show_Picture`           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 26       | `extern Start_Level`            | `Start_Level` is not in this file. The linker finds it in another file. |
| 27       | `extern Step_Level`             | `Step_Level` is not in this file. The linker finds it in another file. |
| 29       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 35       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 36       | `Title:`                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 37       | `db "Level", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 39       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 40       | `File_Pictures:`                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 41       | `db "../wads/otex.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 42       | `File_Map:`                     | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 43       | `db "../wads/book.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 44       | `Name_Of_Map:`                  | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 45       | `db "MAP01", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 51       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 61       | `main:`                         | The function `main` begins here. What it does: Plays our map. |
| 62       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 63       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `lea rcx, [Title]`              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `call Open_Screen`              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 66       | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 68       | `lea rcx, [File_Pictures]`      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 70       | `lea rcx, [File_Map]`           | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 72       | `call Load_Colors`              | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 73       | `call Load_Light`               | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 74       | `call Load_Weapons`             | It calls the function `Load_Weapons`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Weapons`. When `Load_Weapons` is done, its `ret` comes back to the next line. What `Load_Weapons` does: Loads the pictures of all weapons. |
| 75       | `call Load_Screen`              | It calls the function `Load_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Screen`. When `Load_Screen` is done, its `ret` comes back to the next line. What `Load_Screen` does: Loads numbers and letters. |
| 76       | `lea rcx, [Name_Of_Map]`        | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `call Start_Level`              | It calls the function `Start_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Level`. When `Start_Level` is done, its `ret` comes back to the next line. What `Start_Level` does: Loads a map and begins it. |
| 78       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 79       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 80       | `.main_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 81       | `call Next_Picture`             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 82       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 83       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 84       | `call Step_Level`               | It calls the function `Step_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Level`. When `Step_Level` is done, its `ret` comes back to the next line. What `Step_Level` does: Runs the whole level. |
| 85       | `call Draw_Level_Now`           | It calls the function `Draw_Level_Now`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Level_Now`. When `Draw_Level_Now` is done, its `ret` comes back to the next line. What `Draw_Level_Now` does: Draws the whole level. |
| 86       | `call Show_Picture`             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 87       | `jmp .main_Next`                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 88       | `.main_Close:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 89       | `call Close_Screen`             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 90       | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 91       | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 92       | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 93       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `level` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK095
PS> ..\engine\build.ps1 level
Built: level.exe
PS> gdb -q .\level.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7ef861450 in main ()
(gdb) x/i $rip
=> 0x7ff7ef861450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 95 level
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 304, line 63: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7ef861450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff7efbf35d0     140702855935440        r8  0x643130           6566192              * rip    0x7ff7ef861454     <main+4>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x63f558           6550872                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x76c0f359eadd     130571088554717        cs     0x33               51
  rdx 0x63e400           6546432                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff7ef861450` and is now `0x7ff7ef861454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 304, line 64: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff7ef861454 <main+4>:    lea    rcx,[rip+0x119ba5]        # 0x7ff7ef97b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7efbf35d0     140702855935440        r8  0x643130           6566192              * rip    0x7ff7ef86145b     <main+11>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x63f558           6550872                eflags 0x206              [ PF IF ]
* rcx 0x7ff7ef97b000     140702853345280        r10 0x76c0f359eadd     130571088554717        cs     0x33               51
  rdx 0x63e400           6546432                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7ef97b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7ef97b000`. `rip` was `0x7ff7ef861454` and is now `0x7ff7ef86145b`. The instruction is 7 bytes long (`48 8d 0d a5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 304, line 65: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff7ef86145b <main+11>:    call   0x7ff7ef863740 <Open_Screen>
(gdb) nexti
[New Thread 13992.0x22b0]
[New Thread 13992.0x66e8]
[New Thread 13992.0xe40]
[New Thread 13992.0x2414]
[Thread 13992.0x2414 exited with code 0]
[New Thread 13992.0x4b0]
[New Thread 13992.0x68e8]
[New Thread 13992.0x1358]
[New Thread 13992.0xb58]
[Thread 13992.0xb58 exited with code 0]
[Thread 13992.0x4b0 exited with code 1]
[New Thread 13992.0x34c4]
[New Thread 13992.0x2af4]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff7ef861460     <main+16>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbf35d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff7ef97b000` and is now `0x3c`. `rdx` was `0x63e400` and is now `0x71c18690`. `r8` was `0x643130` and is now `0xe3830d20`. `r9` was `0x63f558` and is now `0xbeeb8da01859f727`. `r10` was `0x76c0f359eadd` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff7ef86145b` and is now `0x7ff7ef861460`. The instruction is 5 bytes long (`e8 e0 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 304, line 66: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff7ef861460 <main+16>:    lea    rcx,[rip+0x119b9f]        # 0x7ff7ef97b006 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff7ef861467     <main+23>
  rbx 0x7ff7efbf3490     140702855935120        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff7ef97b006     140702853345286        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7ef97b006` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff7ef97b006`. `rip` was `0x7ff7ef861460` and is now `0x7ff7ef861467`. The instruction is 7 bytes long (`48 8d 0d 9f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 304, line 67: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff7ef861467 <main+23>:    call   0x7ff7ef8649fc <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef86146c     <main+28>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xcdbc461          215729249            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff7ef97b006` and is now `0xcdbc461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff7ef861467` and is now `0x7ff7ef86146c`. The instruction is 5 bytes long (`e8 90 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 304, line 68: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff7ef86146c <main+28>:    lea    rcx,[rip+0x119ba9]        # 0x7ff7ef97b01c <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef861473     <main+35>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff7ef97b01c     140702853345308        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7ef97b01c` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xcdbc461` and is now `0x7ff7ef97b01c`. `rip` was `0x7ff7ef86146c` and is now `0x7ff7ef861473`. The instruction is 7 bytes long (`48 8d 0d a9 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 304, line 69: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff7ef861473 <main+35>:    call   0x7ff7ef8649fc <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef861478     <main+40>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x11207914         287340820              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7ef97b01c` and is now `0x11207914`. `rip` was `0x7ff7ef861473` and is now `0x7ff7ef861478`. The instruction is 5 bytes long (`e8 84 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 304, line 70: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff7ef861478 <main+40>:    lea    rcx,[rip+0x119bae]        # 0x7ff7ef97b02d <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef86147f     <main+47>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff7ef97b02d     140702853345325        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7ef97b02d` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x11207914` and is now `0x7ff7ef97b02d`. `rip` was `0x7ff7ef861478` and is now `0x7ff7ef86147f`. The instruction is 7 bytes long (`48 8d 0d ae 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 304, line 71: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x7ff7ef86147f <main+47>:    call   0x7ff7ef8649fc <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef861484     <main+52>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xaa74008          178733064            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7ef97b02d` and is now `0xaa74008`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x7ff7ef86147f` and is now `0x7ff7ef861484`. The instruction is 5 bytes long (`e8 78 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 304, line 72: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff7ef861484 <main+52>:    call   0x7ff7ef862fe0 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef861489     <main+57>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xbaec16c          196002156              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff7efa70bdc     140702854351836        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xaa74008` and is now `0x100`. `r10` was `0x5000000000000000` and is now `0xbaec16c`. `r11` was `0x0` and is now `0x7ff7efa70bdc`. `rip` was `0x7ff7ef861484` and is now `0x7ff7ef861489`. The instruction is 5 bytes long (`e8 57 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 304, line 73: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x7ff7ef861489 <main+57>:    call   0x7ff7ef862c70 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r8  0x1                1                    * rip    0x7ff7ef86148e     <main+62>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x5ffd70           6290800                eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0xfefefefefefefeff -72340172838076673     cs     0x33               51
* rdx 0xffffffff         4294967295           * r11 0x8080808080808080 -9187201950435737472   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Load_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x5`. `rcx` was `0x100` and is now `0x0`. `rdx` was `0x10000` and is now `0xffffffff`. `r8` was `0x7ffffffffffffffc` and is now `0x1`. `r9` was `0x0` and is now `0x5ffd70`. `r10` was `0xbaec16c` and is now `0xfefefefefefefeff`. `r11` was `0x7ff7efa70bdc` and is now `0x8080808080808080`. `rip` was `0x7ff7ef861489` and is now `0x7ff7ef86148e`. The instruction is 5 bytes long (`e8 e2 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 304, line 74: `call Load_Weapons`

*load the weapons*

```text
(gdb) x/i $rip
=> 0x7ff7ef86148e <main+62>:    call   0x7ff7ef86514b <Load_Weapons>
(gdb) nexti
(gdb) info registers
* rax 0x100000000        4294967296           * r8  0xc                12                   * rip    0x7ff7ef861493     <main+67>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x6c               108                    eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7                7                      cs     0x33               51
* rdx 0x7ff7ef993d50     140702853446992      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Load_Weapons`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x100000000`. `rcx` was `0x0` and is now `0x3`. `rdx` was `0xffffffff` and is now `0x7ff7ef993d50`. `r8` was `0x1` and is now `0xc`. `r9` was `0x5ffd70` and is now `0x6c`. `r10` was `0xfefefefefefefeff` and is now `0x7`. `r11` was `0x8080808080808080` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef86148e` and is now `0x7ff7ef861493`. The instruction is 5 bytes long (`e8 b8 3c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 304, line 75: `call Load_Screen`

*load numbers and letters*

```text
(gdb) x/i $rip
=> 0x7ff7ef861493 <main+67>:    call   0x7ff7ef862630 <Load_Screen>
(gdb) nexti
(gdb) info registers
* rax 0x53               83                   * r8  0x55               85                   * rip    0x7ff7ef861498     <main+72>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x7                7                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                    * r10 0x7ff7efa70abc     140702854351548        cs     0x33               51
  rdx 0x7ff7ef993d50     140702853446992      * r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Load_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x100000000` and is now `0x53`. `r8` was `0xc` and is now `0x55`. `r9` was `0x6c` and is now `0x7`. `r10` was `0x7` and is now `0x7ff7efa70abc`. `r11` was `0x7ff7efbe66f8` and is now `0x5ffc20`. `rip` was `0x7ff7ef861493` and is now `0x7ff7ef861498`. The instruction is 5 bytes long (`e8 98 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 304, line 76: `lea rcx, [Name_Of_Map]`

*load the name*

```text
(gdb) x/i $rip
=> 0x7ff7ef861498 <main+72>:    lea    rcx,[rip+0x119b9f]        # 0x7ff7ef97b03e <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x53               83                     r8  0x55               85                   * rip    0x7ff7ef86149f     <main+79>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x7                7                      eflags 0x206              [ PF IF ]
* rcx 0x7ff7ef97b03e     140702853345342        r10 0x7ff7efa70abc     140702854351548        cs     0x33               51
  rdx 0x7ff7ef993d50     140702853446992        r11 0x5ffc20           6290464                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7ef97b03e` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x3` and is now `0x7ff7ef97b03e`. `rip` was `0x7ff7ef861498` and is now `0x7ff7ef86149f`. The instruction is 7 bytes long (`48 8d 0d 9f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 304, line 77: `call Start_Level`

*load the map*

```text
(gdb) x/i $rip
=> 0x7ff7ef86149f <main+79>:    call   0x7ff7ef862c03 <Start_Level>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0xffffffff         4294967295           * rip    0x7ff7ef8614a4     <main+84>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0xee               238                  * eflags 0x202              [ IF ]
* rcx 0xaa73416          178730006            * r10 0xac0cda0          180407712              cs     0x33               51
* rdx 0x2                2                    * r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Start_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x53` and is now `0x1`. `rcx` was `0x7ff7ef97b03e` and is now `0xaa73416`. `rdx` was `0x7ff7ef993d50` and is now `0x2`. `r8` was `0x55` and is now `0xffffffff`. `r9` was `0x7` and is now `0xee`. `r10` was `0x7ff7efa70abc` and is now `0xac0cda0`. `r11` was `0x5ffc20` and is now `0x15`. `rip` was `0x7ff7ef86149f` and is now `0x7ff7ef8614a4`. The instruction is 5 bytes long (`e8 5f 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 304, line 78: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a4 <main+84>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xffffffff         4294967295           * rip    0x7ff7ef8614a6     <main+86>
  rbx 0x7ff7efbf3490     140702855935120        r9  0xee               238                    eflags 0x202              [ IF ]
  rcx 0xaa73416          178730006              r10 0xac0cda0          180407712              cs     0x33               51
  rdx 0x2                2                      r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614a4` and is now `0x7ff7ef8614a6`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 304, line 79: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a6 <main+86>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xffffffff         4294967295           * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0xee               238                    eflags 0x202              [ IF ]
  rcx 0xaa73416          178730006              r10 0xac0cda0          180407712              cs     0x33               51
  rdx 0x2                2                      r11 0x15               21                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614a6` and is now `0x7ff7ef8614a8`. The instruction is 2 bytes long (`74 1a`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xaa73416` and is now `0x5ffdc0`. `rdx` was `0x2` and is now `0x0`. `r8` was `0xffffffff` and is now `0x7ffffffffffffffc`. `r9` was `0xee` and is now `0x10000`. `r10` was `0xac0cda0` and is now `0x0`. `r11` was `0x15` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0xc1f0`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0xc1f0` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 65 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 71 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 72 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 79 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 80 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 82 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 85 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 86 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 87 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 89 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 92 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 93 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 94 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 96 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 99 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 100 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 101 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 103 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 106 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 108 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 110 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 113 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b6 <main.main_Next+14>:    call   0x7ff7ef862bbf <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7efbeb048     140702855901256      * r8  0x96f5630          158291504            * rip    0x7ff7ef8614bb     <main.main_Next+19>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x96f5630          158291504              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x97a7000          159019008              cs     0x33               51
* rdx 0x7ff7efbeb048     140702855901256      * r11 0x7ff7efbe66f8     140702855882488        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7efbeb048`. `rcx` was `0xac0db80` and is now `0xff`. `rdx` was `0x7ff7efbe673c` and is now `0x7ff7efbeb048`. `r8` was `0x7ffffffffffffffc` and is now `0x96f5630`. `r9` was `0x10000` and is now `0x96f5630`. `r10` was `0x0` and is now `0x97a7000`. `r11` was `0xac0b8d0` and is now `0x7ff7efbe66f8`. `rip` was `0x7ff7ef8614b6` and is now `0x7ff7ef8614bb`. The instruction is 5 bytes long (`e8 04 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 114 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614bb <main.main_Next+19>:    call   0x7ff7ef8637a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7ef8614c0     <main.main_Next+24>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x67cfd0           6803408              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7efbeb048` and is now `0x1`. `rcx` was `0xff` and is now `0x67cfd0`. `rdx` was `0x7ff7efbeb048` and is now `0x0`. `r8` was `0x96f5630` and is now `0x0`. `r9` was `0x96f5630` and is now `0x0`. `r10` was `0x97a7000` and is now `0x1`. `r11` was `0x7ff7efbe66f8` and is now `0x3c0800`. `rip` was `0x7ff7ef8614bb` and is now `0x7ff7ef8614c0`. The instruction is 5 bytes long (`e8 e4 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 115 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614c0 <main.main_Next+24>:    jmp    0x7ff7ef8614a8 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7ef8614a8     <main.main_Next>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x67cfd0           6803408                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3c0800           3934208                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7ef8614c0` and is now `0x7ff7ef8614a8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614a8 <main.main_Next>:    call   0x7ff7ef863765 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614ad     <main.main_Next+5>
  rbx 0x7ff7efbf3490     140702855935120      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x67cfd0` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x3c0800` and is now `0x246`. `rip` was `0x7ff7ef8614a8` and is now `0x7ff7ef8614ad`. The instruction is 5 bytes long (`e8 b8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 117 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614ad <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614af     <main.main_Next+7>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7ef8614ad` and is now `0x7ff7ef8614af`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614af <main.main_Next+7>:    je     0x7ff7ef8614c2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b1     <main.main_Next+9>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7ef8614af` and is now `0x7ff7ef8614b1`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x7ff7ef8614b1 <main.main_Next+9>:    call   0x7ff7ef862b71 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7ef8614b6     <main.main_Next+14>
  rbx 0x7ff7efbf3490     140702855935120        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0xac0db80          180411264              r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7efbe673c     140702855882556      * r11 0xac0b8d0          180402384              ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63e400           6546432                es     0x2b               43
  rbp 0x7ff7efbf3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x63b070           6533232                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7efbf3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7efbf3490
0x5ffe80:    0x0000000000000001    0x00007ff7ef8610c9
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0xac0db80`. `rdx` was `0x0` and is now `0x7ff7efbe673c`. `r11` was `0x246` and is now `0xac0b8d0`. `rip` was `0x7ff7ef8614b1` and is now `0x7ff7ef8614b6`. The instruction is 5 bytes long (`e8 bb 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 119 of the 304 steps of `level`.** You find all of them in the extra book [66-health.pdf](../textbook/steps/66-health.pdf).

---

## More Programs

The extra book [66-health.pdf](../textbook/steps/66-health.pdf) shows the steps of the other programs of this chapter, too: `broken` (303), `fixed` (304), `heal` (751), `next` (394), `time` (53), `waves` (449).

[Back to Week 95](WEEK095.md)
