# Week 81a: Every Line and Every Step in GDB

This is the second notebook of [Week 81](WEEK081.md), *Walls: Corners, Triangles and Laying a Texture*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `one.asm`: the source code

```nasm
;
; FILE: one.asm
;
; DESCRIPTION:
; One wall with one picture on it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Corners                                                  ; corners of the shape to draw
extern Draw_Shape                                               ; draws the shape in Corners
extern Eye                                                      ; where the player looks from
extern Get_Wall                                                 ; gets a picture for walls
extern Load_Colors                                              ; loads the 256 colors of the game
extern memcpy                                                   ; copies bytes
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Stop_View                                                ; goes back to flat drawing

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "One wall", 0                                       ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
  align     8                                                   ; begin at a multiple of 8
Wanted:
  dq        "OSPRTA40"                                          ; name of the picture
My_Wall:
  dd        -100.0, 150.0, 0.0, 0.0, 1.0                        ; corner 0, at the bottom left
  dd        -100.0, 150.0, 128.0, 0.0, 0.0                      ; corner 1, at the top left
  dd        150.0, 150.0, 128.0, 1.0, 0.0                       ; corner 2, at the top right
  dd        150.0, 150.0, 0.0, 1.0, 1.0                         ; corner 3, at the bottom right
Start_Eye:
  dd        0.0, 0.0, 64.0                                      ; X, Y and height
  dd        70.0                                                ; degrees where it looks

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a single wall.
;
; @details Each corner knows its place on the map and in the picture.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  call      Load_Colors                                         ; load the colors
  mov       rcx, [Wanted]                                       ; load the name of the picture
  call      Get_Wall                                            ; get it
  mov       ebx, eax                                            ; keep its number
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
  call      Set_View                                            ; make the three arrows
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Start_View                                          ; now corners are places on the map
  lea       rcx, [Corners]                                      ; load address of the shape
  lea       rdx, [My_Wall]                                      ; load address of our wall
  mov       r8d, 4*Corner_size                                  ; load the number of bytes
  call      memcpy                                              ; copy all four corners
  mov       ecx, ebx                                            ; load the number of the picture
  mov       edx, 4                                              ; four corners
  mov       r8d, 255                                            ; full light
  call      Draw_Shape                                          ; draw the wall
  call      Stop_View                                           ; now corners are pixels again
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                            | **What it does**                                             |
| -------- | ----------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                       | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`             | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                    | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`               | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern Corners`                    | `Corners` is not in this file. The linker finds it in a library. |
| 19       | `extern Draw_Shape`                 | `Draw_Shape` is not in this file. The linker finds it in another file. |
| 20       | `extern Eye`                        | `Eye` is not in this file. The linker finds it in a library. |
| 21       | `extern Get_Wall`                   | `Get_Wall` is not in this file. The linker finds it in another file. |
| 22       | `extern Load_Colors`                | `Load_Colors` is not in this file. The linker finds it in another file. |
| 23       | `extern memcpy`                     | `memcpy` is not in this file. The linker finds it in a library. |
| 24       | `extern Next_Picture`               | `Next_Picture` is not in this file. The linker finds it in another file. |
| 25       | `extern Open_Screen`                | `Open_Screen` is not in this file. The linker finds it in another file. |
| 26       | `extern Set_View`                   | `Set_View` is not in this file. The linker finds it in another file. |
| 27       | `extern Show_Picture`               | `Show_Picture` is not in this file. The linker finds it in another file. |
| 28       | `extern Start_View`                 | `Start_View` is not in this file. The linker finds it in another file. |
| 29       | `extern Stop_View`                  | `Stop_View` is not in this file. The linker finds it in another file. |
| 31       | `global main`                       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 37       | `section .data`                     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 38       | `Title:`                            | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 39       | `db "One wall", 0`                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 40       | `File_Base:`                        | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 41       | `db "../wads/freedoom2.wad", 0`     | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 42       | `File_Pictures:`                    | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 43       | `db "../wads/otex.wad", 0`          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 44       | `align 8`                           | It leaves bytes empty until the address is divisible by 8.   |
| 45       | `Wanted:`                           | A name for the memory that follows. In the code, `Wanted` is the address of its first byte, and `[Wanted]` is what lies there. |
| 46       | `dq "OSPRTA40"`                     | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 47       | `My_Wall:`                          | A name for the memory that follows. In the code, `My_Wall` is the address of its first byte, and `[My_Wall]` is what lies there. |
| 48       | `dd -100.0, 150.0, 0.0, 0.0, 1.0`   | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 49       | `dd -100.0, 150.0, 128.0, 0.0, 0.0` | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 50       | `dd 150.0, 150.0, 128.0, 1.0, 0.0`  | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 51       | `dd 150.0, 150.0, 0.0, 1.0, 1.0`    | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 52       | `Start_Eye:`                        | A name for the memory that follows. In the code, `Start_Eye` is the address of its first byte, and `[Start_Eye]` is what lies there. |
| 53       | `dd 0.0, 0.0, 64.0`                 | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 54       | `dd 70.0`                           | It writes a number into memory. `dd` means 4 bytes for each number. |
| 60       | `section .text`                     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 70       | `main:`                             | The function `main` begins here. What it does: Draws a single wall. |
| 71       | `.main_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 72       | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 73       | `sub rsp, 48`                       | It makes `rsp` 48 smaller. That takes 48 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 74       | `lea rcx, [Title]`                  | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 75       | `call Open_Screen`                  | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 76       | `lea rcx, [File_Base]`              | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `call Add_Wad`                      | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 78       | `lea rcx, [File_Pictures]`          | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 79       | `call Add_Wad`                      | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 80       | `call Load_Colors`                  | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 81       | `mov rcx, [Wanted]`                 | It goes to the memory at the place that is called `Wanted`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 82       | `call Get_Wall`                     | It calls the function `Get_Wall`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Wall`. When `Get_Wall` is done, its `ret` comes back to the next line. What `Get_Wall` does: Gets a picture for walls. |
| 83       | `mov ebx, eax`                      | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 84       | `movups xmm0, [Start_Eye]`          | It copies four floats (16 bytes) from the memory at the place that is called `Start_Eye` into `xmm0`. The address may be any address. No flag changes. |
| 85       | `movups [Eye], xmm0`                | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Eye`. The address may be any address. No flag changes. |
| 86       | `call Set_View`                     | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 87       | `.main_Next:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 88       | `call Next_Picture`                 | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 89       | `test eax, eax`                     | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 90       | `jz .main_Close`                    | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 91       | `call Start_View`                   | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 92       | `lea rcx, [Corners]`                | It works out the address of `Corners` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `lea rdx, [My_Wall]`                | It works out the address of `My_Wall` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 94       | `mov r8d, 4*Corner_size`            | It puts the number `4*Corner_size` into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 95       | `call memcpy`                       | It calls the function `memcpy`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `memcpy`. When `memcpy` is done, its `ret` comes back to the next line. What `memcpy` does: copies bytes. |
| 96       | `mov ecx, ebx`                      | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 97       | `mov edx, 4`                        | It puts the number 4 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 98       | `mov r8d, 255`                      | It puts the number 255 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 99       | `call Draw_Shape`                   | It calls the function `Draw_Shape`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Shape`. When `Draw_Shape` is done, its `ret` comes back to the next line. What `Draw_Shape` does: Draws the shape in Corners. |
| 100      | `call Stop_View`                    | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 101      | `call Show_Picture`                 | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 102      | `jmp .main_Next`                    | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 103      | `.main_Close:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 104      | `call Close_Screen`                 | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 105      | `.main_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 106      | `xor eax, eax`                      | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 107      | `add rsp, 48`                       | It adds 48 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 108      | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 109      | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `one` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK081
PS> ..\engine\build.ps1 one
Built: one.exe
PS> gdb -q .\one.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7a4471450 in main ()
(gdb) x/i $rip
=> 0x7ff7a4471450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 81 one
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 38, line 72: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a4471450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a48035d0     140701593515472        r8  0x7de7e0           8251360              * rip    0x7ff7a4471451     <main+1>
  rbx 0x7ff7a4803490     140701593515152        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd90687828695     238622066509461        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a4588100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7a4803490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7a4471450` and is now `0x7ff7a4471451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 80 a4 f7 7f 00 00`. As a number that is `0x7ff7a4803490`.

#### Step 2 of 38, line 73: `sub rsp, 48`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a4471451 <main+1>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a48035d0     140701593515472        r8  0x7de7e0           8251360              * rip    0x7ff7a4471455     <main+5>
  rbx 0x7ff7a4803490     140701593515152        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd90687828695     238622066509461        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 48 = 6291024 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe50`. `rip` was `0x7ff7a4471451` and is now `0x7ff7a4471455`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 38, line 74: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff7a4471455 <main+5>:    lea    rcx,[rip+0x119ba4]        # 0x7ff7a458b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a48035d0     140701593515472        r8  0x7de7e0           8251360              * rip    0x7ff7a447145c     <main+12>
  rbx 0x7ff7a4803490     140701593515152        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
* rcx 0x7ff7a458b000     140701590925312        r10 0xd90687828695     238622066509461        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a458b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7a458b000`. `rip` was `0x7ff7a4471455` and is now `0x7ff7a447145c`. The instruction is 7 bytes long (`48 8d 0d a4 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 38, line 75: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff7a447145c <main+12>:    call   0x7ff7a4473790 <Open_Screen>
(gdb) nexti
[New Thread 8516.0x3cbc]
[New Thread 8516.0x447c]
[New Thread 8516.0x64b8]
[New Thread 8516.0x2470]
[Thread 8516.0x2470 exited with code 0]
[New Thread 8516.0x5a30]
[New Thread 8516.0x35a4]
[New Thread 8516.0x5cdc]
[New Thread 8516.0x6898]
[Thread 8516.0x6898 exited with code 0]
[Thread 8516.0x5a30 exited with code 1]
[New Thread 8516.0x96c]
[New Thread 8516.0x5e38]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff7a4471461     <main+17>
  rbx 0x7ff7a4803490     140701593515152      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x35, 0x37, 0x2d, 0x77, 0x61, 0x6c, 0x6c, 0x73}, v8_half = {0x35, 0x37, 0x2d, 0x77, 0x61, 0x6c, 0x6c, 0x73}, v4_float = {0x370035, 0x77002d, 0x6c0061, 0x73006c}, v2_double = {0x77002d00370035, 0x73006c006c0061}, v16_int8 = {0x35, 0x0, 0x37, 0x0, 0x2d, 0x0, 0x77, 0x0, 0x61, 0x0, 0x6c, 0x0, 0x6c, 0x0, 0x73, 0x0}, v8_int16 = {0x35, 0x37, 0x2d, 0x77, 0x61, 0x6c, 0x6c, 0x73}, v4_int32 = {0x370035, 0x77002d, 0x6c0061, 0x73006c}, v2_int64 = {0x77002d00370035, 0x73006c006c0061}, uint128 = 0x73006c006c00610077002d00370035}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7a48035d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff7a458b000` and is now `0x3c`. `rdx` was `0x7d8a30` and is now `0x71c18690`. `r8` was `0x7de7e0` and is now `0xe3830d20`. `r9` was `0x7d9b88` and is now `0xbeeb8da01859f727`. `r10` was `0xd90687828695` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff7a447145c` and is now `0x7ff7a4471461`. The instruction is 5 bytes long (`e8 2f 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 38, line 76: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff7a4471461 <main+17>:    lea    rcx,[rip+0x119ba1]        # 0x7ff7a458b009 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff7a4471468     <main+24>
  rbx 0x7ff7a4803490     140701593515152        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff7a458b009     140701590925321        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a458b009` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff7a458b009`. `rip` was `0x7ff7a4471461` and is now `0x7ff7a4471468`. The instruction is 7 bytes long (`48 8d 0d a1 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 38, line 77: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff7a4471468 <main+24>:    call   0x7ff7a4474a4c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a447146d     <main+29>
  rbx 0x7ff7a4803490     140701593515152      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xcd37461          215184481            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff7a458b009` and is now `0xcd37461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff7a4471468` and is now `0x7ff7a447146d`. The instruction is 5 bytes long (`e8 df 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 38, line 78: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff7a447146d <main+29>:    lea    rcx,[rip+0x119bab]        # 0x7ff7a458b01f <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a4471474     <main+36>
  rbx 0x7ff7a4803490     140701593515152        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff7a458b01f     140701590925343        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a458b01f` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xcd37461` and is now `0x7ff7a458b01f`. `rip` was `0x7ff7a447146d` and is now `0x7ff7a4471474`. The instruction is 7 bytes long (`48 8d 0d ab 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 38, line 79: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff7a4471474 <main+36>:    call   0x7ff7a4474a4c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a4471479     <main+41>
  rbx 0x7ff7a4803490     140701593515152        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x11182914         286796052              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7a458b01f` and is now `0x11182914`. `rip` was `0x7ff7a4471474` and is now `0x7ff7a4471479`. The instruction is 5 bytes long (`e8 d3 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 38, line 80: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff7a4471479 <main+41>:    call   0x7ff7a4473010 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a447147e     <main+46>
  rbx 0x7ff7a4803490     140701593515152        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xba6716c          195457388              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff7a4680bdc     140701591931868        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x11182914` and is now `0x100`. `r10` was `0x0` and is now `0xba6716c`. `r11` was `0x0` and is now `0x7ff7a4680bdc`. `rip` was `0x7ff7a4471479` and is now `0x7ff7a447147e`. The instruction is 5 bytes long (`e8 92 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 38, line 81: `mov rcx, [Wanted]`

*load the name of the picture*

```text
(gdb) x/i $rip
=> 0x7ff7a447147e <main+46>:    mov    rcx,QWORD PTR [rip+0x119bab]        # 0x7ff7a458b030 <Wanted>
(gdb) x/8xb 0x7ff7a458b030
0x7ff7a458b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a4471485     <main+53>
  rbx 0x7ff7a4803490     140701593515152        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x303441545250534f 3473473043023549263    r10 0xba6716c          195457388              cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff7a4680bdc     140701591931868        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
(gdb) x/8xb 0x7ff7a458b030
0x7ff7a458b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a458b030`. That is the place that we call `Wanted`. It copies 8 bytes from the memory at `[Wanted]` into `rcx`. The number is `0x303441545250534f`. Before, `rcx` held 256 (in hex `0x100`). That old number is gone now. The memory at `[Wanted]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x100` and is now `0x303441545250534f`. `rip` was `0x7ff7a447147e` and is now `0x7ff7a4471485`. The instruction is 7 bytes long (`48 8b 0d ab 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a458b030` (`Wanted`): `4f 53 50 52 54 41 34 30`. The lowest byte stands first. Reading does not change them. As a number that is `0x303441545250534f`.

#### Step 11 of 38, line 82: `call Get_Wall`

*get it*

```text
(gdb) x/i $rip
=> 0x7ff7a4471485 <main+53>:    call   0x7ff7a4473458 <Get_Wall>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x3                3                    * rip    0x7ff7a447148a     <main+58>
  rbx 0x7ff7a4803490     140701593515152      * r9  0x80               128                  * eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff7a45a3d50     140701591027024        cs     0x33               51
* rdx 0x7ff7a45a3d50     140701591027024      * r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde1, 0x2801, 0x0, 0x0}, v2_double = {0x280100000de1, 0x0}, v16_int8 = {0xe1, 0xd, 0x0, 0x0, 0x1, 0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde1, 0x2801, 0x0, 0x0}, v2_int64 = {0x280100000de1, 0x0}, uint128 = 0x280100000de1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v8_half = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v4_float = {0x7b000005, 0x0, 0x3, 0x0}, v2_double = {0x7b000005, 0x3}, v16_int8 = {0x5, 0x0, 0x0, 0x7b, 0x0, 0x0, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v4_int32 = {0x7b000005, 0x0, 0x3, 0x0}, v2_int64 = {0x7b000005, 0x3}, uint128 = 0x3000000007b000005}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x1, 0x0, 0x0}, v2_double = {0x100000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x1, 0x0, 0x0}, v2_int64 = {0x100000000, 0x0}, uint128 = 0x100000000}
```

- **What:** It calls a function that we did not write: `Get_Wall`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x303441545250534f` and is now `0x3`. `rdx` was `0x10000` and is now `0x7ff7a45a3d50`. `r8` was `0x7ffffffffffffffc` and is now `0x3`. `r9` was `0x0` and is now `0x80`. `r10` was `0xba6716c` and is now `0x7ff7a45a3d50`. `r11` was `0x7ff7a4680bdc` and is now `0x5ffc60`. `rip` was `0x7ff7a4471485` and is now `0x7ff7a447148a`. The instruction is 5 bytes long (`e8 ce 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 38, line 83: `mov ebx, eax`

*keep its number*

```text
(gdb) x/i $rip
=> 0x7ff7a447148a <main+58>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x3                3                    * rip    0x7ff7a447148c     <main+60>
* rbx 0x1                1                      r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff7a45a3d50     140701591027024        cs     0x33               51
  rdx 0x7ff7a45a3d50     140701591027024        r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `1`. Before, `ebx` held `0xa4803490`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff7a4803490` and is now `0x1`. `rip` was `0x7ff7a447148a` and is now `0x7ff7a447148c`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 38, line 84: `movups xmm0, [Start_Eye]`

*load all four numbers*

```text
(gdb) x/i $rip
=> 0x7ff7a447148c <main+60>:    movups xmm0,XMMWORD PTR [rip+0x119bf5]        # 0x7ff7a458b088 <Start_Eye>
(gdb) x/16xb 0x7ff7a458b088
0x7ff7a458b088 <Start_Eye>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff7a458b090 <Start_Eye+8>:    0x00    0x00    0x80    0x42    0x00    0x00    0x8c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x3                3                    * rip    0x7ff7a4471493     <main+67>
  rbx 0x1                1                      r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff7a45a3d50     140701591027024        cs     0x33               51
  rdx 0x7ff7a45a3d50     140701591027024        r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
(gdb) x/16xb 0x7ff7a458b088
0x7ff7a458b088 <Start_Eye>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff7a458b090 <Start_Eye+8>:    0x00    0x00    0x80    0x42    0x00    0x00    0x8c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_float = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_double = {0x0, 0x428c000042800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x42, 0x0, 0x0, 0x8c, 0x42}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_int32 = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_int64 = {0x0, 0x428c000042800000}, uint128 = 0x428c0000428000000000000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a458b088`. That is the place that we call `Start_Eye`. It copies 16 bytes at once from the memory at `[Start_Eye]` into `xmm0`. These are four floats: ` 0 0 64 70`
- **Registers:**  `rip` was `0x7ff7a447148c` and is now `0x7ff7a4471493`. The instruction is 7 bytes long (`0f 10 05 f5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7a458b088` (`Start_Eye`): `00 00 00 00 00 00 00 00 00 00 80 42 00 00 8c 42`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 38, line 85: `movups [Eye], xmm0`

*the angle lies behind the height*

```text
(gdb) x/i $rip
=> 0x7ff7a4471493 <main+67>:    movups XMMWORD PTR [rip+0x324e52],xmm0        # 0x7ff7a47962ec <Eye>
(gdb) x/16xb 0x7ff7a47962ec
0x7ff7a47962ec <Eye>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff7a47962f4 <Eye+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x3                3                    * rip    0x7ff7a447149a     <main+74>
  rbx 0x1                1                      r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff7a45a3d50     140701591027024        cs     0x33               51
  rdx 0x7ff7a45a3d50     140701591027024        r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
(gdb) x/16xb 0x7ff7a47962ec
0x7ff7a47962ec <Eye>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff7a47962f4 <Eye+8>:    0x00    0x00    0x80    0x42    0x00    0x00    0x8c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_float = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_double = {0x0, 0x428c000042800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x42, 0x0, 0x0, 0x8c, 0x42}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_int32 = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_int64 = {0x0, 0x428c000042800000}, uint128 = 0x428c0000428000000000000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7a47962ec`. It copies 16 bytes at once from `xmm0` into the memory at `[Eye]`. These are four floats: ` 0 0 64 70`
- **Registers:**  `rip` was `0x7ff7a4471493` and is now `0x7ff7a447149a`. The instruction is 7 bytes long (`0f 11 05 52 4e 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7a47962ec` were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00 00 00 80 42 00 00 8c 42`. The lowest byte stands first.

#### Step 15 of 38, line 86: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x7ff7a447149a <main+74>:    call   0x7ff7a4474500 <Set_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x3                3                    * rip    0x7ff7a447149f     <main.main_Next>
  rbx 0x1                1                      r9  0x80               128                  * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7a45a3d50     140701591027024        cs     0x33               51
  rdx 0x7ff7a45a3d50     140701591027024        r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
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
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7a447149a` and is now `0x7ff7a447149f`. The instruction is 5 bytes long (`e8 61 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 38, line 88: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff7a447149f <main.main_Next>:    call   0x7ff7a44737b5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a44714a4     <main.main_Next+5>
  rbx 0x1                1                    * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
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
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x3` and is now `0x5ffdc0`. `rdx` was `0x7ff7a45a3d50` and is now `0x0`. `r8` was `0x3` and is now `0x7ffffffffffffffc`. `r9` was `0x80` and is now `0x10000`. `r10` was `0x7ff7a45a3d50` and is now `0x0`. `r11` was `0x5ffc60` and is now `0x246`. `rip` was `0x7ff7a447149f` and is now `0x7ff7a44714a4`. The instruction is 5 bytes long (`e8 11 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 38, line 89: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7a44714a4 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a44714a6     <main.main_Next+7>
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7a44714a4` and is now `0x7ff7a44714a6`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 38, line 90: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7a44714a6 <main.main_Next+7>:    je     0x7ff7a44714e4 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a44714a8     <main.main_Next+9>
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7a44714a6` and is now `0x7ff7a44714a8`. The instruction is 2 bytes long (`74 3c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 38, line 91: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff7a44714a8 <main.main_Next+9>:    call   0x7ff7a4474902 <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x95f3980          157235584            * rip    0x7ff7a44714ad     <main.main_Next+14>
  rbx 0x1                1                    * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x95f3a40          157235776              r10 0x0                0                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2ccccfd}, v2_double = {0x0, 0xc2ccccfd3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xfd, 0xcc, 0xcc, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2ccccfd}, v2_int64 = {0x0, 0xc2ccccfd3fccccfd}, uint128 = 0xc2ccccfd3fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_double = {0x3f708fee3eaf1d6c, 0xc100000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xc1}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0xc100000000000000}, uint128 = 0xc1000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_double = {0x3f708fee3eaf1d6c, 0xc100000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xc1}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0xc100000000000000}, uint128 = 0xc1000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0x80000000}, v2_double = {0x3f708fee3eaf1d6c, 0x8000000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0x80000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0x8000000000000000}, uint128 = 0x80000000000000003f708fee3eaf1d6c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x95f3a40`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x95f3980`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x246` and is now `0x0`. `rip` was `0x7ff7a44714a8` and is now `0x7ff7a44714ad`. The instruction is 5 bytes long (`e8 55 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 38, line 92: `lea rcx, [Corners]`

*load address of the shape*

```text
(gdb) x/i $rip
=> 0x7ff7a44714ad <main.main_Next+14>:    lea    rcx,[rip+0x384eec]        # 0x7ff7a47f63a0 <Corners>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x95f3980          157235584            * rip    0x7ff7a44714b4     <main.main_Next+21>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff7a47f63a0     140701593461664        r10 0x0                0                      cs     0x33               51
  rdx 0x5ffe28           6290984                r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a47f63a0` goes into `rcx`.
- **Registers:**  `rcx` was `0x95f3a40` and is now `0x7ff7a47f63a0`. `rip` was `0x7ff7a44714ad` and is now `0x7ff7a44714b4`. The instruction is 7 bytes long (`48 8d 0d ec 4e 38 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 38, line 93: `lea rdx, [My_Wall]`

*load address of our wall*

```text
(gdb) x/i $rip
=> 0x7ff7a44714b4 <main.main_Next+21>:    lea    rdx,[rip+0x119b7d]        # 0x7ff7a458b038 <My_Wall>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x95f3980          157235584            * rip    0x7ff7a44714bb     <main.main_Next+28>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff7a47f63a0     140701593461664        r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7a458b038     140701590925368        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a458b038` goes into `rdx`. This is the address of `My_Wall`.
- **Registers:**  `rdx` was `0x5ffe28` and is now `0x7ff7a458b038`. `rip` was `0x7ff7a44714b4` and is now `0x7ff7a44714bb`. The instruction is 7 bytes long (`48 8d 15 7d 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 38, line 94: `mov r8d, 4*Corner_size`

*load the number of bytes*

```text
(gdb) x/i $rip
=> 0x7ff7a44714bb <main.main_Next+28>:    mov    r8d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x50               80                   * rip    0x7ff7a44714c1     <main.main_Next+34>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff7a47f63a0     140701593461664        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff7a458b038     140701590925368        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** It puts the number 80 (in hex `0x50`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x95f3980`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x95f3980` and is now `0x50`. `rip` was `0x7ff7a44714bb` and is now `0x7ff7a44714c1`. The instruction is 6 bytes long (`41 b8 50 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 38, line 95: `call memcpy`

*copy all four corners*

```text
(gdb) x/i $rip
=> 0x7ff7a44714c1 <main.main_Next+34>:    call   0x7ff7a4589ed0 <memcpy>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7a47f63a0     140701593461664        r8  0x50               80                   * rip    0x7ff7a44714c6     <main.main_Next+39>
  rbx 0x1                1                    * r9  0x60               96                     eflags 0x206              [ PF IF ]
  rcx 0x7ff7a47f63a0     140701593461664      * r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x7ff7a458b038     140701590925368      * r11 0x7ffd15f9e5a3     140724972152227        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2c80000, 0x43160000, 0x0, 0x0}, v2_double = {0x43160000c2c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0xc2, 0x0, 0x0, 0x16, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2c80000, 0x43160000, 0x0, 0x0}, v2_int64 = {0x43160000c2c80000, 0x0}, uint128 = 0x43160000c2c80000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4316, 0x0, 0x4316}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4316, 0x0, 0x4316}, v4_float = {0x0, 0x0, 0x43160000, 0x43160000}, v2_double = {0x0, 0x4316000043160000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x16, 0x43, 0x0, 0x0, 0x16, 0x43}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4316, 0x0, 0x4316}, v4_int32 = {0x0, 0x0, 0x43160000, 0x43160000}, v2_int64 = {0x0, 0x4316000043160000}, uint128 = 0x43160000431600000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x4316}, v8_half = {0x0, 0x4300, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x4316}, v4_float = {0x43000000, 0x3f800000, 0x0, 0x43160000}, v2_double = {0x3f80000043000000, 0x4316000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x16, 0x43}, v8_int16 = {0x0, 0x4300, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x4316}, v4_int32 = {0x43000000, 0x3f800000, 0x0, 0x43160000}, v2_int64 = {0x3f80000043000000, 0x4316000000000000}, uint128 = 0x43160000000000003f80000043000000}
```

- **What:** It calls a function that we did not write: `memcpy`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x7ff7a47f63a0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff7a47f63a0`. `r9` was `0x0` and is now `0x60`. `r10` was `0x0` and is now `0x7ffd15eb0000`. `r11` was `0x0` and is now `0x7ffd15f9e5a3`. `rip` was `0x7ff7a44714c1` and is now `0x7ff7a44714c6`. The instruction is 5 bytes long (`e8 0a 8a 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 38, line 96: `mov ecx, ebx`

*load the number of the picture*

```text
(gdb) x/i $rip
=> 0x7ff7a44714c6 <main.main_Next+39>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a47f63a0     140701593461664        r8  0x50               80                   * rip    0x7ff7a44714c8     <main.main_Next+41>
  rbx 0x1                1                      r9  0x60               96                     eflags 0x206              [ PF IF ]
* rcx 0x1                1                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x7ff7a458b038     140701590925368        r11 0x7ffd15f9e5a3     140724972152227        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `1`. Before, `ecx` held `0xa47f63a0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff7a47f63a0` and is now `0x1`. `rip` was `0x7ff7a44714c6` and is now `0x7ff7a44714c8`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 38, line 97: `mov edx, 4`

*four corners*

```text
(gdb) x/i $rip
=> 0x7ff7a44714c8 <main.main_Next+41>:    mov    edx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a47f63a0     140701593461664        r8  0x50               80                   * rip    0x7ff7a44714cd     <main.main_Next+46>
  rbx 0x1                1                      r9  0x60               96                     eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x4                4                      r11 0x7ffd15f9e5a3     140724972152227        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** It puts the number `4` into `edx`. That fills 4 bytes. Before, `edx` held `0xa458b038`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ff7a458b038` and is now `0x4`. `rip` was `0x7ff7a44714c8` and is now `0x7ff7a44714cd`. The instruction is 5 bytes long (`ba 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 38, line 98: `mov r8d, 255`

*full light*

```text
(gdb) x/i $rip
=> 0x7ff7a44714cd <main.main_Next+46>:    mov    r8d,0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a47f63a0     140701593461664      * r8  0xff               255                  * rip    0x7ff7a44714d3     <main.main_Next+52>
  rbx 0x1                1                      r9  0x60               96                     eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x4                4                      r11 0x7ffd15f9e5a3     140724972152227        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** It puts the number 255 (in hex `0xff`) into `r8d`. That fills 4 bytes. Before, `r8d` held 80 (in hex `0x50`). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x50` and is now `0xff`. `rip` was `0x7ff7a44714cd` and is now `0x7ff7a44714d3`. The instruction is 6 bytes long (`41 b8 ff 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 38, line 99: `call Draw_Shape`

*draw the wall*

```text
(gdb) x/i $rip
=> 0x7ff7a44714d3 <main.main_Next+52>:    call   0x7ff7a4474b90 <Draw_Shape>
(gdb) nexti
(gdb) info registers
* rax 0x7ff7a47fb048     140701593481288      * r8  0x96878b0          157841584            * rip    0x7ff7a44714d8     <main.main_Next+57>
  rbx 0x1                1                    * r9  0x96878b0          157841584              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x970e000          158392320              cs     0x33               51
* rdx 0x7ff7a47fb048     140701593481288        r11 0x7ffd15f9e5a3     140724972152227        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43160000, 0x0, 0x0, 0x0}, v2_double = {0x43160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43160000, 0x0, 0x0, 0x0}, v2_int64 = {0x43160000, 0x0}, uint128 = 0x43160000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Draw_Shape`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7a47f63a0` and is now `0x7ff7a47fb048`. `rcx` was `0x1` and is now `0xff`. `rdx` was `0x4` and is now `0x7ff7a47fb048`. `r8` was `0xff` and is now `0x96878b0`. `r9` was `0x60` and is now `0x96878b0`. `r10` was `0x7ffd15eb0000` and is now `0x970e000`. `rip` was `0x7ff7a44714d3` and is now `0x7ff7a44714d8`. The instruction is 5 bytes long (`e8 b8 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 38, line 100: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff7a44714d8 <main.main_Next+57>:    call   0x7ff7a447494e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x95f7e40          157253184            * rip    0x7ff7a44714dd     <main.main_Next+62>
  rbx 0x1                1                    * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x95f81a0          157254048            * r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x5ff9e0           6289888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1d6c, 0x3eaf, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaf1d6c, 0x3eaf1d6c, 0x0, 0x0}, v2_double = {0x3eaf1d6c3eaf1d6c, 0x0}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x1d6c, 0x3eaf, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaf1d6c, 0x3eaf1d6c, 0x0, 0x0}, v2_int64 = {0x3eaf1d6c3eaf1d6c, 0x0}, uint128 = 0x3eaf1d6c3eaf1d6c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7a47fb048` and is now `0x0`. `rcx` was `0xff` and is now `0x95f81a0`. `rdx` was `0x7ff7a47fb048` and is now `0x5ffe28`. `r8` was `0x96878b0` and is now `0x95f7e40`. `r9` was `0x96878b0` and is now `0x0`. `r10` was `0x970e000` and is now `0x4`. `r11` was `0x7ffd15f9e5a3` and is now `0x5ff9e0`. `rip` was `0x7ff7a44714d8` and is now `0x7ff7a44714dd`. The instruction is 5 bytes long (`e8 71 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 38, line 101: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7a44714dd <main.main_Next+62>:    call   0x7ff7a44737f4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff7a44714e2     <main.main_Next+67>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x80d130           8442160              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x35c800           3524608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x95f81a0` and is now `0x80d130`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x95f7e40` and is now `0x0`. `r10` was `0x4` and is now `0xc1f0`. `r11` was `0x5ff9e0` and is now `0x35c800`. `rip` was `0x7ff7a44714dd` and is now `0x7ff7a44714e2`. The instruction is 5 bytes long (`e8 12 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 38, line 102: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff7a44714e2 <main.main_Next+67>:    jmp    0x7ff7a447149f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff7a447149f     <main.main_Next>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x80d130           8442160                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x35c800           3524608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7a44714e2` and is now `0x7ff7a447149f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 38, line 88: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff7a447149f <main.main_Next>:    call   0x7ff7a44737b5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7a44714a4     <main.main_Next+5>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x80d130           8442160              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x35c800           3524608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xc1f0` and is now `0x2`. `rip` was `0x7ff7a447149f` and is now `0x7ff7a44714a4`. The instruction is 5 bytes long (`e8 11 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 38, line 89: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff7a44714a4 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7a44714a6     <main.main_Next+7>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x80d130           8442160                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x35c800           3524608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff7a44714a4` and is now `0x7ff7a44714a6`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 38, line 90: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff7a44714a6 <main.main_Next+7>:    je     0x7ff7a44714e4 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff7a44714e4     <main.main_Close>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x80d130           8442160                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x35c800           3524608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7a44714a6` and is now `0x7ff7a44714e4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 38, line 104: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff7a44714e4 <main.main_Close>:    call   0x7ff7a4473802 <Close_Screen>
(gdb) nexti
[Thread 8516.0x5e38 exited with code 0]
[Thread 8516.0x96c exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a44714e9     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff7a45a4aa3     140701591030435        cs     0x33               51
* rdx 0x7ff7a45a4aa3     140701591030435      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x80d130` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff7a45a4aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff7a45a4aa3`. `r11` was `0x35c800` and is now `0x246`. `rip` was `0x7ff7a44714e4` and is now `0x7ff7a44714e9`. The instruction is 5 bytes long (`e8 19 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 38, line 106: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7a44714e9 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a44714eb     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff7a45a4aa3     140701591030435        cs     0x33               51
  rdx 0x7ff7a45a4aa3     140701591030435        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a4803490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7a4803490
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff7a44714e9` and is now `0x7ff7a44714eb`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 38, line 107: `add rsp, 48`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a44714eb <main.main_Pop_Registers+2>:    add    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a44714ef     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff7a45a4aa3     140701591030435        cs     0x33               51
  rdx 0x7ff7a45a4aa3     140701591030435        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7a4803490    0x00007ff7a44710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a4588100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 48 = 6291072 and puts the result into `rsp`. It gives 48 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe80`. `rip` was `0x7ff7a44714eb` and is now `0x7ff7a44714ef`. The instruction is 4 bytes long (`48 83 c4 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 37 of 38, line 108: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a44714ef <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a44714f0     <main.main_Pop_Regi…
* rbx 0x7ff7a4803490     140701593515152        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff7a45a4aa3     140701591030435        cs     0x33               51
  rdx 0x7ff7a45a4aa3     140701591030435        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a44710c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a4588100    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7a4803490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x1` and is now `0x7ff7a4803490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7a44714ef` and is now `0x7ff7a44714f0`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 80 a4 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 38 of 38, line 109: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7a44714f0 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a44710c9     <__tmainCRTStartup+…
  rbx 0x7ff7a4803490     140701593515152        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff7a45a4aa3     140701591030435        cs     0x33               51
  rdx 0x7ff7a45a4aa3     140701591030435        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2c               44                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff7a4803498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a4588100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7a44710c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7a44714f0` and is now `0x7ff7a44710c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 47 a4 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `tiles.asm`: the source code

```nasm
;
; FILE: tiles.asm
;
; DESCRIPTION:
; Solution: the same picture four times.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Corners                                                  ; corners of the shape to draw
extern Draw_Shape                                               ; draws the shape in Corners
extern Eye                                                      ; where the player looks from
extern Get_Wall                                                 ; gets a picture for walls
extern Load_Colors                                              ; loads the 256 colors of the game
extern memcpy                                                   ; copies bytes
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Stop_View                                                ; goes back to flat drawing

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "One wall", 0                                       ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
  align     8                                                   ; begin at a multiple of 8
Wanted:
  dq        "OSPRTA40"                                          ; name of the picture
My_Wall:
  dd        -100.0, 150.0, 0.0, 0.0, 2.0                        ; corner 0, at the bottom left
  dd        -100.0, 150.0, 128.0, 0.0, 0.0                      ; corner 1, at the top left
  dd        150.0, 150.0, 128.0, 2.0, 0.0                       ; corner 2, at the top right
  dd        150.0, 150.0, 0.0, 2.0, 2.0                         ; corner 3, at the bottom right
Start_Eye:
  dd        0.0, 0.0, 64.0                                      ; X, Y and height
  dd        70.0                                                ; degrees where it looks

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a single wall.
;
; @details Numbers above 1 repeat the picture.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  call      Load_Colors                                         ; load the colors
  mov       rcx, [Wanted]                                       ; load the name of the picture
  call      Get_Wall                                            ; get it
  mov       ebx, eax                                            ; keep its number
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
  call      Set_View                                            ; make the three arrows
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Start_View                                          ; now corners are places on the map
  lea       rcx, [Corners]                                      ; load address of the shape
  lea       rdx, [My_Wall]                                      ; load address of our wall
  mov       r8d, 4*Corner_size                                  ; load the number of bytes
  call      memcpy                                              ; copy all four corners
  mov       ecx, ebx                                            ; load the number of the picture
  mov       edx, 4                                              ; four corners
  mov       r8d, 255                                            ; full light
  call      Draw_Shape                                          ; draw the wall
  call      Stop_View                                           ; now corners are pixels again
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                            | **What it does**                                             |
| -------- | ----------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                       | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`             | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                    | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`               | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern Corners`                    | `Corners` is not in this file. The linker finds it in a library. |
| 19       | `extern Draw_Shape`                 | `Draw_Shape` is not in this file. The linker finds it in another file. |
| 20       | `extern Eye`                        | `Eye` is not in this file. The linker finds it in a library. |
| 21       | `extern Get_Wall`                   | `Get_Wall` is not in this file. The linker finds it in another file. |
| 22       | `extern Load_Colors`                | `Load_Colors` is not in this file. The linker finds it in another file. |
| 23       | `extern memcpy`                     | `memcpy` is not in this file. The linker finds it in a library. |
| 24       | `extern Next_Picture`               | `Next_Picture` is not in this file. The linker finds it in another file. |
| 25       | `extern Open_Screen`                | `Open_Screen` is not in this file. The linker finds it in another file. |
| 26       | `extern Set_View`                   | `Set_View` is not in this file. The linker finds it in another file. |
| 27       | `extern Show_Picture`               | `Show_Picture` is not in this file. The linker finds it in another file. |
| 28       | `extern Start_View`                 | `Start_View` is not in this file. The linker finds it in another file. |
| 29       | `extern Stop_View`                  | `Stop_View` is not in this file. The linker finds it in another file. |
| 31       | `global main`                       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 37       | `section .data`                     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 38       | `Title:`                            | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 39       | `db "One wall", 0`                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 40       | `File_Base:`                        | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 41       | `db "../wads/freedoom2.wad", 0`     | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 42       | `File_Pictures:`                    | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 43       | `db "../wads/otex.wad", 0`          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 44       | `align 8`                           | It leaves bytes empty until the address is divisible by 8.   |
| 45       | `Wanted:`                           | A name for the memory that follows. In the code, `Wanted` is the address of its first byte, and `[Wanted]` is what lies there. |
| 46       | `dq "OSPRTA40"`                     | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 47       | `My_Wall:`                          | A name for the memory that follows. In the code, `My_Wall` is the address of its first byte, and `[My_Wall]` is what lies there. |
| 48       | `dd -100.0, 150.0, 0.0, 0.0, 2.0`   | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 49       | `dd -100.0, 150.0, 128.0, 0.0, 0.0` | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 50       | `dd 150.0, 150.0, 128.0, 2.0, 0.0`  | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 51       | `dd 150.0, 150.0, 0.0, 2.0, 2.0`    | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 52       | `Start_Eye:`                        | A name for the memory that follows. In the code, `Start_Eye` is the address of its first byte, and `[Start_Eye]` is what lies there. |
| 53       | `dd 0.0, 0.0, 64.0`                 | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 54       | `dd 70.0`                           | It writes a number into memory. `dd` means 4 bytes for each number. |
| 60       | `section .text`                     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 70       | `main:`                             | The function `main` begins here. What it does: Draws a single wall. |
| 71       | `.main_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 72       | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 73       | `sub rsp, 48`                       | It makes `rsp` 48 smaller. That takes 48 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 74       | `lea rcx, [Title]`                  | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 75       | `call Open_Screen`                  | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 76       | `lea rcx, [File_Base]`              | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `call Add_Wad`                      | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 78       | `lea rcx, [File_Pictures]`          | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 79       | `call Add_Wad`                      | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 80       | `call Load_Colors`                  | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 81       | `mov rcx, [Wanted]`                 | It goes to the memory at the place that is called `Wanted`, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 82       | `call Get_Wall`                     | It calls the function `Get_Wall`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Wall`. When `Get_Wall` is done, its `ret` comes back to the next line. What `Get_Wall` does: Gets a picture for walls. |
| 83       | `mov ebx, eax`                      | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 84       | `movups xmm0, [Start_Eye]`          | It copies four floats (16 bytes) from the memory at the place that is called `Start_Eye` into `xmm0`. The address may be any address. No flag changes. |
| 85       | `movups [Eye], xmm0`                | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Eye`. The address may be any address. No flag changes. |
| 86       | `call Set_View`                     | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 87       | `.main_Next:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 88       | `call Next_Picture`                 | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 89       | `test eax, eax`                     | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 90       | `jz .main_Close`                    | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 91       | `call Start_View`                   | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 92       | `lea rcx, [Corners]`                | It works out the address of `Corners` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `lea rdx, [My_Wall]`                | It works out the address of `My_Wall` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 94       | `mov r8d, 4*Corner_size`            | It puts the number `4*Corner_size` into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 95       | `call memcpy`                       | It calls the function `memcpy`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `memcpy`. When `memcpy` is done, its `ret` comes back to the next line. What `memcpy` does: copies bytes. |
| 96       | `mov ecx, ebx`                      | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 97       | `mov edx, 4`                        | It puts the number 4 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 98       | `mov r8d, 255`                      | It puts the number 255 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 99       | `call Draw_Shape`                   | It calls the function `Draw_Shape`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Shape`. When `Draw_Shape` is done, its `ret` comes back to the next line. What `Draw_Shape` does: Draws the shape in Corners. |
| 100      | `call Stop_View`                    | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 101      | `call Show_Picture`                 | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 102      | `jmp .main_Next`                    | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 103      | `.main_Close:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 104      | `call Close_Screen`                 | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 105      | `.main_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 106      | `xor eax, eax`                      | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 107      | `add rsp, 48`                       | It adds 48 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 108      | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 109      | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `tiles` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK081
PS> ..\engine\build.ps1 tiles
Built: tiles.exe
PS> gdb -q .\tiles.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6a7c11450 in main ()
(gdb) x/i $rip
=> 0x7ff6a7c11450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 81 tiles
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 38, line 72: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6a7c11450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a7fa35d0     140697356875216        r8  0x77e800           7858176              * rip    0x7ff6a7c11451     <main+1>
  rbx 0x7ff6a7fa3490     140697356874896        r9  0x779ba8           7838632                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xce7169541a6c     226986493745772        cs     0x33               51
  rdx 0x778a50           7834192                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6a7d28100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6a7fa3490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6a7c11450` and is now `0x7ff6a7c11451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 fa a7 f6 7f 00 00`. As a number that is `0x7ff6a7fa3490`.

#### Step 2 of 38, line 73: `sub rsp, 48`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6a7c11451 <main+1>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a7fa35d0     140697356875216        r8  0x77e800           7858176              * rip    0x7ff6a7c11455     <main+5>
  rbx 0x7ff6a7fa3490     140697356874896        r9  0x779ba8           7838632                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xce7169541a6c     226986493745772        cs     0x33               51
  rdx 0x778a50           7834192                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 48 = 6291024 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe50`. `rip` was `0x7ff6a7c11451` and is now `0x7ff6a7c11455`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 38, line 74: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff6a7c11455 <main+5>:    lea    rcx,[rip+0x119ba4]        # 0x7ff6a7d2b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a7fa35d0     140697356875216        r8  0x77e800           7858176              * rip    0x7ff6a7c1145c     <main+12>
  rbx 0x7ff6a7fa3490     140697356874896        r9  0x779ba8           7838632                eflags 0x206              [ PF IF ]
* rcx 0x7ff6a7d2b000     140697354285056        r10 0xce7169541a6c     226986493745772        cs     0x33               51
  rdx 0x778a50           7834192                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6a7d2b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6a7d2b000`. `rip` was `0x7ff6a7c11455` and is now `0x7ff6a7c1145c`. The instruction is 7 bytes long (`48 8d 0d a4 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 38, line 75: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6a7c1145c <main+12>:    call   0x7ff6a7c13790 <Open_Screen>
(gdb) nexti
[New Thread 21096.0xcf4]
[New Thread 21096.0x4418]
[New Thread 21096.0x2308]
[New Thread 21096.0x1bfc]
[Thread 21096.0x1bfc exited with code 0]
[New Thread 21096.0x2628]
[New Thread 21096.0x1240]
[New Thread 21096.0x585c]
[New Thread 21096.0x5160]
[Thread 21096.0x5160 exited with code 0]
[Thread 21096.0x2628 exited with code 1]
[New Thread 21096.0x66a8]
[New Thread 21096.0x371c]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6a7c11461     <main+17>
  rbx 0x7ff6a7fa3490     140697356874896      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x35, 0x37, 0x2d, 0x77, 0x61, 0x6c, 0x6c, 0x73}, v8_half = {0x35, 0x37, 0x2d, 0x77, 0x61, 0x6c, 0x6c, 0x73}, v4_float = {0x370035, 0x77002d, 0x6c0061, 0x73006c}, v2_double = {0x77002d00370035, 0x73006c006c0061}, v16_int8 = {0x35, 0x0, 0x37, 0x0, 0x2d, 0x0, 0x77, 0x0, 0x61, 0x0, 0x6c, 0x0, 0x6c, 0x0, 0x73, 0x0}, v8_int16 = {0x35, 0x37, 0x2d, 0x77, 0x61, 0x6c, 0x6c, 0x73}, v4_int32 = {0x370035, 0x77002d, 0x6c0061, 0x73006c}, v2_int64 = {0x77002d00370035, 0x73006c006c0061}, uint128 = 0x73006c006c00610077002d00370035}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6a7fa35d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff6a7d2b000` and is now `0x3c`. `rdx` was `0x778a50` and is now `0x71c18690`. `r8` was `0x77e800` and is now `0xe3830d20`. `r9` was `0x779ba8` and is now `0xbeeb8da01859f727`. `r10` was `0xce7169541a6c` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6a7c1145c` and is now `0x7ff6a7c11461`. The instruction is 5 bytes long (`e8 2f 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 38, line 76: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6a7c11461 <main+17>:    lea    rcx,[rip+0x119ba1]        # 0x7ff6a7d2b009 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6a7c11468     <main+24>
  rbx 0x7ff6a7fa3490     140697356874896        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff6a7d2b009     140697354285065        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6a7d2b009` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff6a7d2b009`. `rip` was `0x7ff6a7c11461` and is now `0x7ff6a7c11468`. The instruction is 7 bytes long (`48 8d 0d a1 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 38, line 77: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff6a7c11468 <main+24>:    call   0x7ff6a7c14a4c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c1146d     <main+29>
  rbx 0x7ff6a7fa3490     140697356874896      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xcdbf461          215741537            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff6a7d2b009` and is now `0xcdbf461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff6a7c11468` and is now `0x7ff6a7c1146d`. The instruction is 5 bytes long (`e8 df 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 38, line 78: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6a7c1146d <main+29>:    lea    rcx,[rip+0x119bab]        # 0x7ff6a7d2b01f <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c11474     <main+36>
  rbx 0x7ff6a7fa3490     140697356874896        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6a7d2b01f     140697354285087        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6a7d2b01f` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xcdbf461` and is now `0x7ff6a7d2b01f`. `rip` was `0x7ff6a7c1146d` and is now `0x7ff6a7c11474`. The instruction is 7 bytes long (`48 8d 0d ab 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 38, line 79: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff6a7c11474 <main+36>:    call   0x7ff6a7c14a4c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c11479     <main+41>
  rbx 0x7ff6a7fa3490     140697356874896        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x11220914         287443220              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6a7d2b01f` and is now `0x11220914`. `rip` was `0x7ff6a7c11474` and is now `0x7ff6a7c11479`. The instruction is 5 bytes long (`e8 d3 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 38, line 80: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff6a7c11479 <main+41>:    call   0x7ff6a7c13010 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c1147e     <main+46>
  rbx 0x7ff6a7fa3490     140697356874896        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xbaef16c          196014444              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff6a7e20bdc     140697355291612        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x11220914` and is now `0x100`. `r10` was `0x0` and is now `0xbaef16c`. `r11` was `0x0` and is now `0x7ff6a7e20bdc`. `rip` was `0x7ff6a7c11479` and is now `0x7ff6a7c1147e`. The instruction is 5 bytes long (`e8 92 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 38, line 81: `mov rcx, [Wanted]`

*load the name of the picture*

```text
(gdb) x/i $rip
=> 0x7ff6a7c1147e <main+46>:    mov    rcx,QWORD PTR [rip+0x119bab]        # 0x7ff6a7d2b030 <Wanted>
(gdb) x/8xb 0x7ff6a7d2b030
0x7ff6a7d2b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c11485     <main+53>
  rbx 0x7ff6a7fa3490     140697356874896        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x303441545250534f 3473473043023549263    r10 0xbaef16c          196014444              cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff6a7e20bdc     140697355291612        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
(gdb) x/8xb 0x7ff6a7d2b030
0x7ff6a7d2b030 <Wanted>:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6a7d2b030`. That is the place that we call `Wanted`. It copies 8 bytes from the memory at `[Wanted]` into `rcx`. The number is `0x303441545250534f`. Before, `rcx` held 256 (in hex `0x100`). That old number is gone now. The memory at `[Wanted]` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x100` and is now `0x303441545250534f`. `rip` was `0x7ff6a7c1147e` and is now `0x7ff6a7c11485`. The instruction is 7 bytes long (`48 8b 0d ab 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6a7d2b030` (`Wanted`): `4f 53 50 52 54 41 34 30`. The lowest byte stands first. Reading does not change them. As a number that is `0x303441545250534f`.

#### Step 11 of 38, line 82: `call Get_Wall`

*get it*

```text
(gdb) x/i $rip
=> 0x7ff6a7c11485 <main+53>:    call   0x7ff6a7c13458 <Get_Wall>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x3                3                    * rip    0x7ff6a7c1148a     <main+58>
  rbx 0x7ff6a7fa3490     140697356874896      * r9  0x80               128                  * eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff6a7d43d50     140697354386768        cs     0x33               51
* rdx 0x7ff6a7d43d50     140697354386768      * r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde1, 0x2801, 0x0, 0x0}, v2_double = {0x280100000de1, 0x0}, v16_int8 = {0xe1, 0xd, 0x0, 0x0, 0x1, 0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde1, 0x2801, 0x0, 0x0}, v2_int64 = {0x280100000de1, 0x0}, uint128 = 0x280100000de1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v8_half = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v4_float = {0x7b000005, 0x0, 0x3, 0x0}, v2_double = {0x7b000005, 0x3}, v16_int8 = {0x5, 0x0, 0x0, 0x7b, 0x0, 0x0, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v4_int32 = {0x7b000005, 0x0, 0x3, 0x0}, v2_int64 = {0x7b000005, 0x3}, uint128 = 0x3000000007b000005}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x1, 0x0, 0x0}, v2_double = {0x100000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x1, 0x0, 0x0}, v2_int64 = {0x100000000, 0x0}, uint128 = 0x100000000}
```

- **What:** It calls a function that we did not write: `Get_Wall`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x303441545250534f` and is now `0x3`. `rdx` was `0x10000` and is now `0x7ff6a7d43d50`. `r8` was `0x7ffffffffffffffc` and is now `0x3`. `r9` was `0x0` and is now `0x80`. `r10` was `0xbaef16c` and is now `0x7ff6a7d43d50`. `r11` was `0x7ff6a7e20bdc` and is now `0x5ffc60`. `rip` was `0x7ff6a7c11485` and is now `0x7ff6a7c1148a`. The instruction is 5 bytes long (`e8 ce 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 38, line 83: `mov ebx, eax`

*keep its number*

```text
(gdb) x/i $rip
=> 0x7ff6a7c1148a <main+58>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x3                3                    * rip    0x7ff6a7c1148c     <main+60>
* rbx 0x1                1                      r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff6a7d43d50     140697354386768        cs     0x33               51
  rdx 0x7ff6a7d43d50     140697354386768        r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `1`. Before, `ebx` held `0xa7fa3490`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff6a7fa3490` and is now `0x1`. `rip` was `0x7ff6a7c1148a` and is now `0x7ff6a7c1148c`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 38, line 84: `movups xmm0, [Start_Eye]`

*load all four numbers*

```text
(gdb) x/i $rip
=> 0x7ff6a7c1148c <main+60>:    movups xmm0,XMMWORD PTR [rip+0x119bf5]        # 0x7ff6a7d2b088 <Start_Eye>
(gdb) x/16xb 0x7ff6a7d2b088
0x7ff6a7d2b088 <Start_Eye>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6a7d2b090 <Start_Eye+8>:    0x00    0x00    0x80    0x42    0x00    0x00    0x8c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x3                3                    * rip    0x7ff6a7c11493     <main+67>
  rbx 0x1                1                      r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff6a7d43d50     140697354386768        cs     0x33               51
  rdx 0x7ff6a7d43d50     140697354386768        r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
(gdb) x/16xb 0x7ff6a7d2b088
0x7ff6a7d2b088 <Start_Eye>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6a7d2b090 <Start_Eye+8>:    0x00    0x00    0x80    0x42    0x00    0x00    0x8c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_float = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_double = {0x0, 0x428c000042800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x42, 0x0, 0x0, 0x8c, 0x42}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_int32 = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_int64 = {0x0, 0x428c000042800000}, uint128 = 0x428c0000428000000000000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6a7d2b088`. That is the place that we call `Start_Eye`. It copies 16 bytes at once from the memory at `[Start_Eye]` into `xmm0`. These are four floats: ` 0 0 64 70`
- **Registers:**  `rip` was `0x7ff6a7c1148c` and is now `0x7ff6a7c11493`. The instruction is 7 bytes long (`0f 10 05 f5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6a7d2b088` (`Start_Eye`): `00 00 00 00 00 00 00 00 00 00 80 42 00 00 8c 42`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 38, line 85: `movups [Eye], xmm0`

*the angle lies behind the height*

```text
(gdb) x/i $rip
=> 0x7ff6a7c11493 <main+67>:    movups XMMWORD PTR [rip+0x324e52],xmm0        # 0x7ff6a7f362ec <Eye>
(gdb) x/16xb 0x7ff6a7f362ec
0x7ff6a7f362ec <Eye>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6a7f362f4 <Eye+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x3                3                    * rip    0x7ff6a7c1149a     <main+74>
  rbx 0x1                1                      r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff6a7d43d50     140697354386768        cs     0x33               51
  rdx 0x7ff6a7d43d50     140697354386768        r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
(gdb) x/16xb 0x7ff6a7f362ec
0x7ff6a7f362ec <Eye>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6a7f362f4 <Eye+8>:    0x00    0x00    0x80    0x42    0x00    0x00    0x8c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_float = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_double = {0x0, 0x428c000042800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x42, 0x0, 0x0, 0x8c, 0x42}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_int32 = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_int64 = {0x0, 0x428c000042800000}, uint128 = 0x428c0000428000000000000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6a7f362ec`. It copies 16 bytes at once from `xmm0` into the memory at `[Eye]`. These are four floats: ` 0 0 64 70`
- **Registers:**  `rip` was `0x7ff6a7c11493` and is now `0x7ff6a7c1149a`. The instruction is 7 bytes long (`0f 11 05 52 4e 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6a7f362ec` were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00 00 00 80 42 00 00 8c 42`. The lowest byte stands first.

#### Step 15 of 38, line 86: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x7ff6a7c1149a <main+74>:    call   0x7ff6a7c14500 <Set_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x3                3                    * rip    0x7ff6a7c1149f     <main.main_Next>
  rbx 0x1                1                      r9  0x80               128                  * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6a7d43d50     140697354386768        cs     0x33               51
  rdx 0x7ff6a7d43d50     140697354386768        r11 0x5ffc60           6290528                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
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
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff6a7c1149a` and is now `0x7ff6a7c1149f`. The instruction is 5 bytes long (`e8 61 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 38, line 88: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6a7c1149f <main.main_Next>:    call   0x7ff6a7c137b5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c114a4     <main.main_Next+5>
  rbx 0x1                1                    * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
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
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x3` and is now `0x5ffdc0`. `rdx` was `0x7ff6a7d43d50` and is now `0x0`. `r8` was `0x3` and is now `0x7ffffffffffffffc`. `r9` was `0x80` and is now `0x10000`. `r10` was `0x7ff6a7d43d50` and is now `0x0`. `r11` was `0x5ffc60` and is now `0x246`. `rip` was `0x7ff6a7c1149f` and is now `0x7ff6a7c114a4`. The instruction is 5 bytes long (`e8 11 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 38, line 89: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114a4 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c114a6     <main.main_Next+7>
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6a7c114a4` and is now `0x7ff6a7c114a6`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 38, line 90: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114a6 <main.main_Next+7>:    je     0x7ff6a7c114e4 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c114a8     <main.main_Next+9>
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6a7c114a6` and is now `0x7ff6a7c114a8`. The instruction is 2 bytes long (`74 3c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 38, line 91: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114a8 <main.main_Next+9>:    call   0x7ff6a7c14902 <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x9667280          157708928            * rip    0x7ff6a7c114ad     <main.main_Next+14>
  rbx 0x1                1                    * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x9667340          157709120              r10 0x0                0                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2ccccfd}, v2_double = {0x0, 0xc2ccccfd3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xfd, 0xcc, 0xcc, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2ccccfd}, v2_int64 = {0x0, 0xc2ccccfd3fccccfd}, uint128 = 0xc2ccccfd3fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_double = {0x3f708fee3eaf1d6c, 0xc100000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xc1}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0xc100000000000000}, uint128 = 0xc1000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_double = {0x3f708fee3eaf1d6c, 0xc100000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xc1}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0xc100000000000000}, uint128 = 0xc1000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0x80000000}, v2_double = {0x3f708fee3eaf1d6c, 0x8000000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0x80000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0x8000000000000000}, uint128 = 0x80000000000000003f708fee3eaf1d6c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x5ffdc0` and is now `0x9667340`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x9667280`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x246` and is now `0x0`. `rip` was `0x7ff6a7c114a8` and is now `0x7ff6a7c114ad`. The instruction is 5 bytes long (`e8 55 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 38, line 92: `lea rcx, [Corners]`

*load address of the shape*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114ad <main.main_Next+14>:    lea    rcx,[rip+0x384eec]        # 0x7ff6a7f963a0 <Corners>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x9667280          157708928            * rip    0x7ff6a7c114b4     <main.main_Next+21>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6a7f963a0     140697356821408        r10 0x0                0                      cs     0x33               51
  rdx 0x5ffe28           6290984                r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6a7f963a0` goes into `rcx`.
- **Registers:**  `rcx` was `0x9667340` and is now `0x7ff6a7f963a0`. `rip` was `0x7ff6a7c114ad` and is now `0x7ff6a7c114b4`. The instruction is 7 bytes long (`48 8d 0d ec 4e 38 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 38, line 93: `lea rdx, [My_Wall]`

*load address of our wall*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114b4 <main.main_Next+21>:    lea    rdx,[rip+0x119b7d]        # 0x7ff6a7d2b038 <My_Wall>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x9667280          157708928            * rip    0x7ff6a7c114bb     <main.main_Next+28>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff6a7f963a0     140697356821408        r10 0x0                0                      cs     0x33               51
* rdx 0x7ff6a7d2b038     140697354285112        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6a7d2b038` goes into `rdx`. This is the address of `My_Wall`.
- **Registers:**  `rdx` was `0x5ffe28` and is now `0x7ff6a7d2b038`. `rip` was `0x7ff6a7c114b4` and is now `0x7ff6a7c114bb`. The instruction is 7 bytes long (`48 8d 15 7d 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 38, line 94: `mov r8d, 4*Corner_size`

*load the number of bytes*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114bb <main.main_Next+28>:    mov    r8d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x50               80                   * rip    0x7ff6a7c114c1     <main.main_Next+34>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7ff6a7f963a0     140697356821408        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff6a7d2b038     140697354285112        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** It puts the number 80 (in hex `0x50`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9667280`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9667280` and is now `0x50`. `rip` was `0x7ff6a7c114bb` and is now `0x7ff6a7c114c1`. The instruction is 6 bytes long (`41 b8 50 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 38, line 95: `call memcpy`

*copy all four corners*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114c1 <main.main_Next+34>:    call   0x7ff6a7d29ed0 <memcpy>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6a7f963a0     140697356821408        r8  0x50               80                   * rip    0x7ff6a7c114c6     <main.main_Next+39>
  rbx 0x1                1                    * r9  0x60               96                     eflags 0x206              [ PF IF ]
  rcx 0x7ff6a7f963a0     140697356821408      * r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x7ff6a7d2b038     140697354285112      * r11 0x7ffd15f9e5a3     140724972152227        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2c80000, 0x43160000, 0x0, 0x0}, v2_double = {0x43160000c2c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0xc2, 0x0, 0x0, 0x16, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2c80000, 0x43160000, 0x0, 0x0}, v2_int64 = {0x43160000c2c80000, 0x0}, uint128 = 0x43160000c2c80000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4316, 0x0, 0x4316}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4316, 0x0, 0x4316}, v4_float = {0x0, 0x0, 0x43160000, 0x43160000}, v2_double = {0x0, 0x4316000043160000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x16, 0x43, 0x0, 0x0, 0x16, 0x43}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4316, 0x0, 0x4316}, v4_int32 = {0x0, 0x0, 0x43160000, 0x43160000}, v2_int64 = {0x0, 0x4316000043160000}, uint128 = 0x43160000431600000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x4316}, v8_half = {0x0, 0x4300, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x4316}, v4_float = {0x43000000, 0x40000000, 0x0, 0x43160000}, v2_double = {0x4000000043000000, 0x4316000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x16, 0x43}, v8_int16 = {0x0, 0x4300, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x4316}, v4_int32 = {0x43000000, 0x40000000, 0x0, 0x43160000}, v2_int64 = {0x4000000043000000, 0x4316000000000000}, uint128 = 0x43160000000000004000000043000000}
```

- **What:** It calls a function that we did not write: `memcpy`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x7ff6a7f963a0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff6a7f963a0`. `r9` was `0x0` and is now `0x60`. `r10` was `0x0` and is now `0x7ffd15eb0000`. `r11` was `0x0` and is now `0x7ffd15f9e5a3`. `rip` was `0x7ff6a7c114c1` and is now `0x7ff6a7c114c6`. The instruction is 5 bytes long (`e8 0a 8a 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 38, line 96: `mov ecx, ebx`

*load the number of the picture*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114c6 <main.main_Next+39>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a7f963a0     140697356821408        r8  0x50               80                   * rip    0x7ff6a7c114c8     <main.main_Next+41>
  rbx 0x1                1                      r9  0x60               96                     eflags 0x206              [ PF IF ]
* rcx 0x1                1                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x7ff6a7d2b038     140697354285112        r11 0x7ffd15f9e5a3     140724972152227        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `1`. Before, `ecx` held `0xa7f963a0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff6a7f963a0` and is now `0x1`. `rip` was `0x7ff6a7c114c6` and is now `0x7ff6a7c114c8`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 38, line 97: `mov edx, 4`

*four corners*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114c8 <main.main_Next+41>:    mov    edx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a7f963a0     140697356821408        r8  0x50               80                   * rip    0x7ff6a7c114cd     <main.main_Next+46>
  rbx 0x1                1                      r9  0x60               96                     eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x4                4                      r11 0x7ffd15f9e5a3     140724972152227        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** It puts the number `4` into `edx`. That fills 4 bytes. Before, `edx` held `0xa7d2b038`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ff6a7d2b038` and is now `0x4`. `rip` was `0x7ff6a7c114c8` and is now `0x7ff6a7c114cd`. The instruction is 5 bytes long (`ba 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 38, line 98: `mov r8d, 255`

*full light*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114cd <main.main_Next+46>:    mov    r8d,0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a7f963a0     140697356821408      * r8  0xff               255                  * rip    0x7ff6a7c114d3     <main.main_Next+52>
  rbx 0x1                1                      r9  0x60               96                     eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x4                4                      r11 0x7ffd15f9e5a3     140724972152227        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** It puts the number 255 (in hex `0xff`) into `r8d`. That fills 4 bytes. Before, `r8d` held 80 (in hex `0x50`). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x50` and is now `0xff`. `rip` was `0x7ff6a7c114cd` and is now `0x7ff6a7c114d3`. The instruction is 6 bytes long (`41 b8 ff 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 38, line 99: `call Draw_Shape`

*draw the wall*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114d3 <main.main_Next+52>:    call   0x7ff6a7c14b90 <Draw_Shape>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6a7f9b048     140697356841032      * r8  0x96c9850          158111824            * rip    0x7ff6a7c114d8     <main.main_Next+57>
  rbx 0x1                1                    * r9  0x96c9850          158111824              eflags 0x206              [ PF IF ]
* rcx 0xff               255                  * r10 0x977afd0          158838736              cs     0x33               51
* rdx 0x7ff6a7f9b048     140697356841032        r11 0x7ffd15f9e5a3     140724972152227        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43160000, 0x0, 0x0, 0x0}, v2_double = {0x43160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43160000, 0x0, 0x0, 0x0}, v2_int64 = {0x43160000, 0x0}, uint128 = 0x43160000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Draw_Shape`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6a7f963a0` and is now `0x7ff6a7f9b048`. `rcx` was `0x1` and is now `0xff`. `rdx` was `0x4` and is now `0x7ff6a7f9b048`. `r8` was `0xff` and is now `0x96c9850`. `r9` was `0x60` and is now `0x96c9850`. `r10` was `0x7ffd15eb0000` and is now `0x977afd0`. `rip` was `0x7ff6a7c114d3` and is now `0x7ff6a7c114d8`. The instruction is 5 bytes long (`e8 b8 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 38, line 100: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114d8 <main.main_Next+57>:    call   0x7ff6a7c1494e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x96a8fc0          157978560            * rip    0x7ff6a7c114dd     <main.main_Next+62>
  rbx 0x1                1                    * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x96a9320          157979424            * r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x5ff9e0           6289888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1d6c, 0x3eaf, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eaf1d6c, 0x3eaf1d6c, 0x0, 0x0}, v2_double = {0x3eaf1d6c3eaf1d6c, 0x0}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0x6c, 0x1d, 0xaf, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x1d6c, 0x3eaf, 0x1d6c, 0x3eaf, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eaf1d6c, 0x3eaf1d6c, 0x0, 0x0}, v2_int64 = {0x3eaf1d6c3eaf1d6c, 0x0}, uint128 = 0x3eaf1d6c3eaf1d6c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6a7f9b048` and is now `0x0`. `rcx` was `0xff` and is now `0x96a9320`. `rdx` was `0x7ff6a7f9b048` and is now `0x5ffe28`. `r8` was `0x96c9850` and is now `0x96a8fc0`. `r9` was `0x96c9850` and is now `0x0`. `r10` was `0x977afd0` and is now `0x4`. `r11` was `0x7ffd15f9e5a3` and is now `0x5ff9e0`. `rip` was `0x7ff6a7c114d8` and is now `0x7ff6a7c114dd`. The instruction is 5 bytes long (`e8 71 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 38, line 101: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114dd <main.main_Next+62>:    call   0x7ff6a7c137f4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6a7c114e2     <main.main_Next+67>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7abb70           8043376              * r10 0x7ffd1197a720     140724898604832        cs     0x33               51
* rdx 0x0                0                    * r11 0x2b7800           2848768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x96a9320` and is now `0x7abb70`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x96a8fc0` and is now `0x0`. `r10` was `0x4` and is now `0x7ffd1197a720`. `r11` was `0x5ff9e0` and is now `0x2b7800`. `rip` was `0x7ff6a7c114dd` and is now `0x7ff6a7c114e2`. The instruction is 5 bytes long (`e8 12 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 38, line 102: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114e2 <main.main_Next+67>:    jmp    0x7ff6a7c1149f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6a7c1149f     <main.main_Next>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7abb70           8043376                r10 0x7ffd1197a720     140724898604832        cs     0x33               51
  rdx 0x0                0                      r11 0x2b7800           2848768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6a7c114e2` and is now `0x7ff6a7c1149f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 38, line 88: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff6a7c1149f <main.main_Next>:    call   0x7ff6a7c137b5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6a7c114a4     <main.main_Next+5>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7abb70           8043376              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2b7800           2848768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x7ffd1197a720` and is now `0x2`. `rip` was `0x7ff6a7c1149f` and is now `0x7ff6a7c114a4`. The instruction is 5 bytes long (`e8 11 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 38, line 89: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114a4 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6a7c114a6     <main.main_Next+7>
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x7abb70           8043376                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2b7800           2848768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6a7c114a4` and is now `0x7ff6a7c114a6`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 38, line 90: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114a6 <main.main_Next+7>:    je     0x7ff6a7c114e4 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6a7c114e4     <main.main_Close>
  rbx 0x1                1                      r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7abb70           8043376                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2b7800           2848768                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6a7c114a6` and is now `0x7ff6a7c114e4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 38, line 104: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114e4 <main.main_Close>:    call   0x7ff6a7c13802 <Close_Screen>
(gdb) nexti
[Thread 21096.0x371c exited with code 0]
[Thread 21096.0x66a8 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c114e9     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff6a7d44aa3     140697354390179        cs     0x33               51
* rdx 0x7ff6a7d44aa3     140697354390179      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7abb70` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff6a7d44aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff6a7d44aa3`. `r11` was `0x2b7800` and is now `0x246`. `rip` was `0x7ff6a7c114e4` and is now `0x7ff6a7c114e9`. The instruction is 5 bytes long (`e8 19 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 38, line 106: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114e9 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c114eb     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff6a7d44aa3     140697354390179        cs     0x33               51
  rdx 0x7ff6a7d44aa3     140697354390179        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a7fa3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a7fa3490
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6a7c114e9` and is now `0x7ff6a7c114eb`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 38, line 107: `add rsp, 48`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114eb <main.main_Pop_Registers+2>:    add    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c114ef     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff6a7d44aa3     140697354390179        cs     0x33               51
  rdx 0x7ff6a7d44aa3     140697354390179        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6a7fa3490    0x00007ff6a7c110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6a7d28100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 48 = 6291072 and puts the result into `rsp`. It gives 48 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe80`. `rip` was `0x7ff6a7c114eb` and is now `0x7ff6a7c114ef`. The instruction is 4 bytes long (`48 83 c4 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 37 of 38, line 108: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114ef <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c114f0     <main.main_Pop_Regi…
* rbx 0x7ff6a7fa3490     140697356874896        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff6a7d44aa3     140697354390179        cs     0x33               51
  rdx 0x7ff6a7d44aa3     140697354390179        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6a7c110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6a7d28100    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6a7fa3490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x1` and is now `0x7ff6a7fa3490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6a7c114ef` and is now `0x7ff6a7c114f0`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 fa a7 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 38 of 38, line 109: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6a7c114f0 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a7c110c9     <__tmainCRTStartup+…
  rbx 0x7ff6a7fa3490     140697356874896        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff6a7d44aa3     140697354390179        cs     0x33               51
  rdx 0x7ff6a7d44aa3     140697354390179        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x778a50           7834192                es     0x2b               43
  rbp 0x7ff6a7fa3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7785e0           7833056                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6a7d28100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6a7c110c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6a7c114f0` and is now `0x7ff6a7c110c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 c1 a7 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `door.asm`: the source code

```nasm
;
; FILE: door.asm
;
; DESCRIPTION:
; Solution: a door that opens by itself.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Walls                                               ; draws all walls of the map
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern IsKeyDown                                                ; asks if a key is held down
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Sector_List                                              ; all rooms of the map
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Step                                                     ; seconds since the last picture
extern Stop_View                                                ; goes back to flat drawing
extern To_Front                                                 ; arrow in front of the eye

global main                                                     ; let the linker see main

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_UP                        equ 265                           ; number of the key
DOOR_ROOM                     equ 3                             ; number of the door on the map

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Door", 0                                           ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Start_Eye:
  dd        300.0, 192.0, 56.0                                  ; X, Y and height
  dd        0.0                                                 ; degrees where it looks
Turn_Speed:
  dd        90.0                                                ; degrees in one second
Fly_Speed:
  dd        200.0                                               ; units in one second
Highest:
  dd        120.0                                               ; so high the door opens
Door_Speed:
  dd        40.0                                                ; units in one second

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens the door slowly.
;
; @details Only one number changes, the height of a ceiling.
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
  call      Load_Pictures                                       ; load the pictures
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
  mov       r10, [Sector_List+List.items]                       ; load address of the rooms
  movss     xmm0, [Door_Speed]                                  ; units in one second
  mulss     xmm0, [Step]                                        ; units in this picture
  addss     xmm0, [r10+DOOR_ROOM*Sector_size+Sector.ceiling]    ; add the height
  minss     xmm0, [Highest]                                     ; no higher than that
  movss     [r10+DOOR_ROOM*Sector_size+Sector.ceiling], xmm0    ; store it
  call      Set_View                                            ; make the three arrows
  call      Start_View                                          ; now corners are places on the map
  call      Draw_Walls                                          ; draw all walls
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

| **Line** | **Code**                                                 | **What it does**                                             |
| -------- | -------------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                            | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`                                  | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                                         | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`                                    | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern Draw_Walls`                                      | `Draw_Walls` is not in this file. The linker finds it in another file. |
| 19       | `extern Eye`                                             | `Eye` is not in this file. The linker finds it in a library. |
| 20       | `extern Eye_Angle`                                       | `Eye_Angle` is not in this file. The linker finds it in a library. |
| 21       | `extern IsKeyDown`                                       | `IsKeyDown` is not in this file. The linker finds it in a library. |
| 22       | `extern Load_Colors`                                     | `Load_Colors` is not in this file. The linker finds it in another file. |
| 23       | `extern Load_Map`                                        | `Load_Map` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Pictures`                                   | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 25       | `extern Next_Picture`                                    | `Next_Picture` is not in this file. The linker finds it in another file. |
| 26       | `extern Open_Screen`                                     | `Open_Screen` is not in this file. The linker finds it in another file. |
| 27       | `extern Sector_List`                                     | `Sector_List` is not in this file. The linker finds it in a library. |
| 28       | `extern Set_View`                                        | `Set_View` is not in this file. The linker finds it in another file. |
| 29       | `extern Show_Picture`                                    | `Show_Picture` is not in this file. The linker finds it in another file. |
| 30       | `extern Start_View`                                      | `Start_View` is not in this file. The linker finds it in another file. |
| 31       | `extern Step`                                            | `Step` is not in this file. The linker finds it in a library. |
| 32       | `extern Stop_View`                                       | `Stop_View` is not in this file. The linker finds it in another file. |
| 33       | `extern To_Front`                                        | `To_Front` is not in this file. The linker finds it in a library. |
| 35       | `global main`                                            | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 37       | `KEY_RIGHT equ 262`                                      | It gives a number a name: `KEY_RIGHT` means `262` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 38       | `KEY_LEFT equ 263`                                       | It gives a number a name: `KEY_LEFT` means `263` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 39       | `KEY_UP equ 265`                                         | It gives a number a name: `KEY_UP` means `265` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 40       | `DOOR_ROOM equ 3`                                        | It gives a number a name: `DOOR_ROOM` means `3` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 46       | `section .data`                                          | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 47       | `Title:`                                                 | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 48       | `db "Door", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 49       | `File_Base:`                                             | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 50       | `db "../wads/freedoom2.wad", 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 51       | `File_Pictures:`                                         | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 52       | `db "../wads/otex.wad", 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 53       | `File_Map:`                                              | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 54       | `db "../wads/book.wad", 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 55       | `Name_Of_Map:`                                           | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 56       | `db "MAP01", 0`                                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 57       | `Start_Eye:`                                             | A name for the memory that follows. In the code, `Start_Eye` is the address of its first byte, and `[Start_Eye]` is what lies there. |
| 58       | `dd 300.0, 192.0, 56.0`                                  | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 59       | `dd 0.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 60       | `Turn_Speed:`                                            | A name for the memory that follows. In the code, `Turn_Speed` is the address of its first byte, and `[Turn_Speed]` is what lies there. |
| 61       | `dd 90.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 62       | `Fly_Speed:`                                             | A name for the memory that follows. In the code, `Fly_Speed` is the address of its first byte, and `[Fly_Speed]` is what lies there. |
| 63       | `dd 200.0`                                               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 64       | `Highest:`                                               | A name for the memory that follows. In the code, `Highest` is the address of its first byte, and `[Highest]` is what lies there. |
| 65       | `dd 120.0`                                               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 66       | `Door_Speed:`                                            | A name for the memory that follows. In the code, `Door_Speed` is the address of its first byte, and `[Door_Speed]` is what lies there. |
| 67       | `dd 40.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 73       | `section .text`                                          | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 83       | `main:`                                                  | The function `main` begins here. What it does: Opens the door slowly. |
| 84       | `.main_Push_Registers:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 85       | `sub rsp, 56`                                            | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 86       | `lea rcx, [Title]`                                       | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `call Open_Screen`                                       | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 88       | `lea rcx, [File_Base]`                                   | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 89       | `call Add_Wad`                                           | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 90       | `lea rcx, [File_Pictures]`                               | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 91       | `call Add_Wad`                                           | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 92       | `lea rcx, [File_Map]`                                    | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `call Add_Wad`                                           | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 94       | `call Load_Colors`                                       | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 95       | `lea rcx, [Name_Of_Map]`                                 | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 96       | `call Load_Map`                                          | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 97       | `test eax, eax`                                          | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 98       | `jz .main_Close`                                         | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 99       | `call Load_Pictures`                                     | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 100      | `movups xmm0, [Start_Eye]`                               | It copies four floats (16 bytes) from the memory at the place that is called `Start_Eye` into `xmm0`. The address may be any address. No flag changes. |
| 101      | `movups [Eye], xmm0`                                     | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Eye`. The address may be any address. No flag changes. |
| 102      | `.main_Next:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 103      | `call Next_Picture`                                      | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 104      | `test eax, eax`                                          | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 105      | `jz .main_Close`                                         | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 106      | `mov ecx, KEY_LEFT`                                      | It puts the number `KEY_LEFT` (that is 263) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 107      | `call IsKeyDown`                                         | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 108      | `test al, al`                                            | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 109      | `jz .main_Right`                                         | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Right`. If no, it simply goes on with the next line. |
| 110      | `movss xmm0, [Turn_Speed]`                               | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 111      | `mulss xmm0, [Step]`                                     | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 112      | `movss xmm1, [Eye_Angle]`                                | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 113      | `addss xmm1, xmm0`                                       | It adds the number in `xmm0` to `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 114      | `movss [Eye_Angle], xmm1`                                | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 115      | `.main_Right:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Right`. |
| 116      | `mov ecx, KEY_RIGHT`                                     | It puts the number `KEY_RIGHT` (that is 262) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 117      | `call IsKeyDown`                                         | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 118      | `test al, al`                                            | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 119      | `jz .main_Fly`                                           | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fly`. If no, it simply goes on with the next line. |
| 120      | `movss xmm0, [Turn_Speed]`                               | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 121      | `mulss xmm0, [Step]`                                     | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 122      | `movss xmm1, [Eye_Angle]`                                | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 123      | `subss xmm1, xmm0`                                       | It subtracts the number in `xmm0` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 124      | `movss [Eye_Angle], xmm1`                                | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 125      | `.main_Fly:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fly`. |
| 126      | `mov ecx, KEY_UP`                                        | It puts the number `KEY_UP` (that is 265) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 127      | `call IsKeyDown`                                         | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 128      | `test al, al`                                            | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 129      | `jz .main_World`                                         | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_World`. If no, it simply goes on with the next line. |
| 130      | `movss xmm2, [Fly_Speed]`                                | It reads a float (4 bytes) from the memory at the place that is called `Fly_Speed` into `xmm2`. The rest of `xmm2` becomes 0. No flag changes. |
| 131      | `mulss xmm2, [Step]`                                     | It multiplies `xmm2` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm2`. No flag changes. |
| 132      | `movss xmm0, [To_Front]`                                 | It reads a float (4 bytes) from the memory at the place that is called `To_Front` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 133      | `mulss xmm0, xmm2`                                       | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 134      | `addss xmm0, [Eye]`                                      | It adds the number in memory at the place that is called `Eye` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 135      | `movss [Eye], xmm0`                                      | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye`. No flag changes. |
| 136      | `movss xmm0, [To_Front+4]`                               | It reads a float (4 bytes) from the memory at the address of `To_Front` plus 4 into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 137      | `mulss xmm0, xmm2`                                       | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 138      | `addss xmm0, [Eye+4]`                                    | It adds the number in memory at the address of `Eye` plus 4 to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 139      | `movss [Eye+4], xmm0`                                    | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Eye` plus 4. No flag changes. |
| 140      | `.main_World:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_World`. |
| 141      | `mov r10, [Sector_List+List.items]`                      | It goes to the memory at the address of `Sector_List` plus the distance of the field `List.items`, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 142      | `movss xmm0, [Door_Speed]`                               | It reads a float (4 bytes) from the memory at the place that is called `Door_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 143      | `mulss xmm0, [Step]`                                     | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 144      | `addss xmm0, [r10+DOOR_ROOM*Sector_size+Sector.ceiling]` | It adds the number in memory at the address in `r10` plus `DOOR_ROOM*Sector_size` plus the distance of the field `Sector.ceiling` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 145      | `minss xmm0, [Highest]`                                  | It compares the float in `xmm0` with the number in memory at the place that is called `Highest`, and keeps the smaller one in `xmm0`. There is no jump. No flag changes. |
| 146      | `movss [r10+DOOR_ROOM*Sector_size+Sector.ceiling], xmm0` | It copies the float (4 bytes) in `xmm0` into the memory at the address in `r10` plus `DOOR_ROOM*Sector_size` plus the distance of the field `Sector.ceiling`. No flag changes. |
| 147      | `call Set_View`                                          | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 148      | `call Start_View`                                        | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 149      | `call Draw_Walls`                                        | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 150      | `call Stop_View`                                         | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 151      | `call Show_Picture`                                      | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 152      | `jmp .main_Next`                                         | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 153      | `.main_Close:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 154      | `call Close_Screen`                                      | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 155      | `.main_Pop_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 156      | `xor eax, eax`                                           | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 157      | `add rsp, 56`                                            | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 158      | `ret`                                                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `door` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK081
PS> ..\engine\build.ps1 door
Built: door.exe
PS> gdb -q .\door.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff75eb71450 in main ()
(gdb) x/i $rip
=> 0x7ff75eb71450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 81 door
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 98, line 85: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff75eb71450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff75ef035d0     140700426450384        r8  0x6af680           7009920              * rip    0x7ff75eb71454     <main+4>
  rbx 0x7ff75ef03490     140700426450064        r9  0x6a9aa8           6986408                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x83ac264c0ba5     144775400131493        cs     0x33               51
  rdx 0x6a8dd0           6983120                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff75eb71450` and is now `0x7ff75eb71454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 98, line 86: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff75eb71454 <main+4>:    lea    rcx,[rip+0x119ba5]        # 0x7ff75ec8b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff75ef035d0     140700426450384        r8  0x6af680           7009920              * rip    0x7ff75eb7145b     <main+11>
  rbx 0x7ff75ef03490     140700426450064        r9  0x6a9aa8           6986408                eflags 0x206              [ PF IF ]
* rcx 0x7ff75ec8b000     140700423860224        r10 0x83ac264c0ba5     144775400131493        cs     0x33               51
  rdx 0x6a8dd0           6983120                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff75ec8b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff75ec8b000`. `rip` was `0x7ff75eb71454` and is now `0x7ff75eb7145b`. The instruction is 7 bytes long (`48 8d 0d a5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 98, line 87: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff75eb7145b <main+11>:    call   0x7ff75eb73870 <Open_Screen>
(gdb) nexti
[New Thread 26152.0x5738]
[New Thread 26152.0x1e7c]
[New Thread 26152.0x5f4c]
[New Thread 26152.0x2878]
[New Thread 26152.0x3b90]
[Thread 26152.0x3b90 exited with code 0]
[New Thread 26152.0x267c]
[New Thread 26152.0x6360]
[New Thread 26152.0x4e30]
[New Thread 26152.0x6570]
[Thread 26152.0x6570 exited with code 0]
[Thread 26152.0x267c exited with code 1]
[New Thread 26152.0x6a50]
[New Thread 26152.0x5570]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff75eb71460     <main+16>
  rbx 0x7ff75ef03490     140700426450064      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x35, 0x37, 0x2d, 0x77, 0x61, 0x6c, 0x6c, 0x73}, v8_half = {0x35, 0x37, 0x2d, 0x77, 0x61, 0x6c, 0x6c, 0x73}, v4_float = {0x370035, 0x77002d, 0x6c0061, 0x73006c}, v2_double = {0x77002d00370035, 0x73006c006c0061}, v16_int8 = {0x35, 0x0, 0x37, 0x0, 0x2d, 0x0, 0x77, 0x0, 0x61, 0x0, 0x6c, 0x0, 0x6c, 0x0, 0x73, 0x0}, v8_int16 = {0x35, 0x37, 0x2d, 0x77, 0x61, 0x6c, 0x6c, 0x73}, v4_int32 = {0x370035, 0x77002d, 0x6c0061, 0x73006c}, v2_int64 = {0x77002d00370035, 0x73006c006c0061}, uint128 = 0x73006c006c00610077002d00370035}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff75ef035d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff75ec8b000` and is now `0x3c`. `rdx` was `0x6a8dd0` and is now `0x71c18690`. `r8` was `0x6af680` and is now `0xe3830d20`. `r9` was `0x6a9aa8` and is now `0xbeeb8da01859f727`. `r10` was `0x83ac264c0ba5` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff75eb7145b` and is now `0x7ff75eb71460`. The instruction is 5 bytes long (`e8 10 24 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 98, line 88: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff75eb71460 <main+16>:    lea    rcx,[rip+0x119b9e]        # 0x7ff75ec8b005 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff75eb71467     <main+23>
  rbx 0x7ff75ef03490     140700426450064        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff75ec8b005     140700423860229        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff75ec8b005` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff75ec8b005`. `rip` was `0x7ff75eb71460` and is now `0x7ff75eb71467`. The instruction is 7 bytes long (`48 8d 0d 9e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 98, line 89: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff75eb71467 <main+23>:    call   0x7ff75eb74b2c <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7146c     <main+28>
  rbx 0x7ff75ef03490     140700426450064      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xcd1f461          215086177            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff75ec8b005` and is now `0xcd1f461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff75eb71467` and is now `0x7ff75eb7146c`. The instruction is 5 bytes long (`e8 c0 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 98, line 90: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff75eb7146c <main+28>:    lea    rcx,[rip+0x119ba8]        # 0x7ff75ec8b01b <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71473     <main+35>
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff75ec8b01b     140700423860251        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff75ec8b01b` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xcd1f461` and is now `0x7ff75ec8b01b`. `rip` was `0x7ff75eb7146c` and is now `0x7ff75eb71473`. The instruction is 7 bytes long (`48 8d 0d a8 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 98, line 91: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff75eb71473 <main+35>:    call   0x7ff75eb74b2c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71478     <main+40>
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x11176914         286746900              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff75ec8b01b` and is now `0x11176914`. `rip` was `0x7ff75eb71473` and is now `0x7ff75eb71478`. The instruction is 5 bytes long (`e8 b4 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 98, line 92: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff75eb71478 <main+40>:    lea    rcx,[rip+0x119bad]        # 0x7ff75ec8b02c <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7147f     <main+47>
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff75ec8b02c     140700423860268        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff75ec8b02c` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x11176914` and is now `0x7ff75ec8b02c`. `rip` was `0x7ff75eb71478` and is now `0x7ff75eb7147f`. The instruction is 7 bytes long (`48 8d 0d ad 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 98, line 93: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x7ff75eb7147f <main+47>:    call   0x7ff75eb74b2c <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71484     <main+52>
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9632108          157491464            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff75ec8b02c` and is now `0x9632108`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x7ff75eb7147f` and is now `0x7ff75eb71484`. The instruction is 5 bytes long (`e8 a8 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 98, line 94: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff75eb71484 <main+52>:    call   0x7ff75eb730f0 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71489     <main+57>
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xba4f16c          195359084              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff75ed80bdc     140700424866780        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x9632108` and is now `0x100`. `r10` was `0x5000000000000000` and is now `0xba4f16c`. `r11` was `0x0` and is now `0x7ff75ed80bdc`. `rip` was `0x7ff75eb71484` and is now `0x7ff75eb71489`. The instruction is 5 bytes long (`e8 67 1c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 98, line 95: `lea rcx, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff75eb71489 <main+57>:    lea    rcx,[rip+0x119bad]        # 0x7ff75ec8b03d <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71490     <main+64>
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff75ec8b03d     140700423860285        r10 0xba4f16c          195359084              cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff75ed80bdc     140700424866780        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff75ec8b03d` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x100` and is now `0x7ff75ec8b03d`. `rip` was `0x7ff75eb71489` and is now `0x7ff75eb71490`. The instruction is 7 bytes long (`48 8d 0d ad 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 98, line 96: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x7ff75eb71490 <main+64>:    call   0x7ff75eb7304b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71495     <main+69>
  rbx 0x7ff75ef03490     140700426450064      * r9  0x6a0070           6946928              * eflags 0x202              [ IF ]
* rcx 0x9630344          157483844            * r10 0x1                1                      cs     0x33               51
* rdx 0x96322d0          157491920            * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff75ec8b03d` and is now `0x9630344`. `rdx` was `0x10000` and is now `0x96322d0`. `r9` was `0x0` and is now `0x6a0070`. `r10` was `0xba4f16c` and is now `0x1`. `r11` was `0x7ff75ed80bdc` and is now `0x1`. `rip` was `0x7ff75eb71490` and is now `0x7ff75eb71495`. The instruction is 5 bytes long (`e8 b6 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 98, line 97: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff75eb71495 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71497     <main+71>
  rbx 0x7ff75ef03490     140700426450064        r9  0x6a0070           6946928                eflags 0x202              [ IF ]
  rcx 0x9630344          157483844              r10 0x1                1                      cs     0x33               51
  rdx 0x96322d0          157491920              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff75eb71495` and is now `0x7ff75eb71497`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 98, line 98: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff75eb71497 <main+71>:    je     0x7ff75eb715c6 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7149d     <main+77>
  rbx 0x7ff75ef03490     140700426450064        r9  0x6a0070           6946928                eflags 0x202              [ IF ]
  rcx 0x9630344          157483844              r10 0x1                1                      cs     0x33               51
  rdx 0x96322d0          157491920              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff75eb71497` and is now `0x7ff75eb7149d`. The instruction is 6 bytes long (`0f 84 29 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 98, line 99: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x7ff75eb7149d <main+77>:    call   0x7ff75eb7354a <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r8  0x13               19                   * rip    0x7ff75eb714a2     <main+82>
  rbx 0x7ff75ef03490     140700426450064      * r9  0x80               128                    eflags 0x202              [ IF ]
* rcx 0x323041484345544f 3616462279400576079  * r10 0x7ff75ee81164     140700425916772        cs     0x33               51
* rdx 0x7ff75eb73342     140700422714178      * r11 0x7ff75ee80fe4     140700425916388        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde1, 0x2801, 0x0, 0x0}, v2_double = {0x280100000de1, 0x0}, v16_int8 = {0xe1, 0xd, 0x0, 0x0, 0x1, 0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde1, 0x2801, 0x0, 0x0}, v2_int64 = {0x280100000de1, 0x0}, uint128 = 0x280100000de1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v8_half = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v4_float = {0x7b000005, 0x0, 0x3, 0x0}, v2_double = {0x7b000005, 0x3}, v16_int8 = {0x5, 0x0, 0x0, 0x7b, 0x0, 0x0, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v4_int32 = {0x7b000005, 0x0, 0x3, 0x0}, v2_int64 = {0x7b000005, 0x3}, uint128 = 0x3000000007b000005}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x1, 0x0, 0x0}, v2_double = {0x100000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x1, 0x0, 0x0}, v2_int64 = {0x100000000, 0x0}, uint128 = 0x100000000}
```

- **What:** It calls a function that we did not write: `Load_Pictures`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x9630344` and is now `0x323041484345544f`. `rdx` was `0x96322d0` and is now `0x7ff75eb73342`. `r8` was `0x7ffffffffffffffc` and is now `0x13`. `r9` was `0x6a0070` and is now `0x80`. `r10` was `0x1` and is now `0x7ff75ee81164`. `r11` was `0x1` and is now `0x7ff75ee80fe4`. `rip` was `0x7ff75eb7149d` and is now `0x7ff75eb714a2`. The instruction is 5 bytes long (`e8 a8 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 98, line 100: `movups xmm0, [Start_Eye]`

*load all four numbers*

```text
(gdb) x/i $rip
=> 0x7ff75eb714a2 <main+82>:    movups xmm0,XMMWORD PTR [rip+0x119b9a]        # 0x7ff75ec8b043 <Start_Eye>
(gdb) x/16xb 0x7ff75ec8b043
0x7ff75ec8b043 <Start_Eye>:    0x00    0x00    0x96    0x43    0x00    0x00    0x40    0x43
0x7ff75ec8b04b <Start_Eye+8>:    0x00    0x00    0x60    0x42    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x13               19                   * rip    0x7ff75eb714a9     <main+89>
  rbx 0x7ff75ef03490     140700426450064        r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x323041484345544f 3616462279400576079    r10 0x7ff75ee81164     140700425916772        cs     0x33               51
  rdx 0x7ff75eb73342     140700422714178        r11 0x7ff75ee80fe4     140700425916388        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/16xb 0x7ff75ec8b043
0x7ff75ec8b043 <Start_Eye>:    0x00    0x00    0x96    0x43    0x00    0x00    0x40    0x43
0x7ff75ec8b04b <Start_Eye+8>:    0x00    0x00    0x60    0x42    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4396, 0x0, 0x4340, 0x0, 0x4260, 0x0, 0x0}, v8_half = {0x0, 0x4396, 0x0, 0x4340, 0x0, 0x4260, 0x0, 0x0}, v4_float = {0x43960000, 0x43400000, 0x42600000, 0x0}, v2_double = {0x4340000043960000, 0x42600000}, v16_int8 = {0x0, 0x0, 0x96, 0x43, 0x0, 0x0, 0x40, 0x43, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4396, 0x0, 0x4340, 0x0, 0x4260, 0x0, 0x0}, v4_int32 = {0x43960000, 0x43400000, 0x42600000, 0x0}, v2_int64 = {0x4340000043960000, 0x42600000}, uint128 = 0x426000004340000043960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ec8b043`. That is the place that we call `Start_Eye`. It copies 16 bytes at once from the memory at `[Start_Eye]` into `xmm0`. These are four floats: ` 300 192 56 0`
- **Registers:**  `rip` was `0x7ff75eb714a2` and is now `0x7ff75eb714a9`. The instruction is 7 bytes long (`0f 10 05 9a 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ec8b043` (`Start_Eye`): `00 00 96 43 00 00 40 43 00 00 60 42 00 00 00 00`. The lowest byte stands first. Reading does not change them.

#### Step 17 of 98, line 101: `movups [Eye], xmm0`

*the angle lies behind the height*

```text
(gdb) x/i $rip
=> 0x7ff75eb714a9 <main+89>:    movups XMMWORD PTR [rip+0x324e3c],xmm0        # 0x7ff75ee962ec <Eye>
(gdb) x/16xb 0x7ff75ee962ec
0x7ff75ee962ec <Eye>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff75ee962f4 <Eye+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x13               19                   * rip    0x7ff75eb714b0     <main.main_Next>
  rbx 0x7ff75ef03490     140700426450064        r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x323041484345544f 3616462279400576079    r10 0x7ff75ee81164     140700425916772        cs     0x33               51
  rdx 0x7ff75eb73342     140700422714178        r11 0x7ff75ee80fe4     140700425916388        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/16xb 0x7ff75ee962ec
0x7ff75ee962ec <Eye>:    0x00    0x00    0x96    0x43    0x00    0x00    0x40    0x43
0x7ff75ee962f4 <Eye+8>:    0x00    0x00    0x60    0x42    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4396, 0x0, 0x4340, 0x0, 0x4260, 0x0, 0x0}, v8_half = {0x0, 0x4396, 0x0, 0x4340, 0x0, 0x4260, 0x0, 0x0}, v4_float = {0x43960000, 0x43400000, 0x42600000, 0x0}, v2_double = {0x4340000043960000, 0x42600000}, v16_int8 = {0x0, 0x0, 0x96, 0x43, 0x0, 0x0, 0x40, 0x43, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4396, 0x0, 0x4340, 0x0, 0x4260, 0x0, 0x0}, v4_int32 = {0x43960000, 0x43400000, 0x42600000, 0x0}, v2_int64 = {0x4340000043960000, 0x42600000}, uint128 = 0x426000004340000043960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee962ec`. It copies 16 bytes at once from `xmm0` into the memory at `[Eye]`. These are four floats: ` 300 192 56 0`
- **Registers:**  `rip` was `0x7ff75eb714a9` and is now `0x7ff75eb714b0`. The instruction is 7 bytes long (`0f 11 05 3c 4e 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff75ee962ec` were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 96 43 00 00 40 43 00 00 60 42 00 00 00 00`. The lowest byte stands first.

#### Step 18 of 98, line 103: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff75eb714b0 <main.main_Next>:    call   0x7ff75eb73895 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714b5     <main.main_Next+5>
  rbx 0x7ff75ef03490     140700426450064      * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x1`. `rcx` was `0x323041484345544f` and is now `0x5ffdc0`. `rdx` was `0x7ff75eb73342` and is now `0x0`. `r8` was `0x13` and is now `0x7ffffffffffffffc`. `r9` was `0x80` and is now `0x10000`. `r10` was `0x7ff75ee81164` and is now `0x0`. `r11` was `0x7ff75ee80fe4` and is now `0x246`. `rip` was `0x7ff75eb714b0` and is now `0x7ff75eb714b5`. The instruction is 5 bytes long (`e8 e0 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 98, line 104: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff75eb714b5 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714b7     <main.main_Next+7>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff75eb714b5` and is now `0x7ff75eb714b7`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 98, line 105: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff75eb714b7 <main.main_Next+7>:    je     0x7ff75eb715c6 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714bd     <main.main_Next+13>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff75eb714b7` and is now `0x7ff75eb714bd`. The instruction is 6 bytes long (`0f 84 09 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 98, line 106: `mov ecx, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff75eb714bd <main.main_Next+13>:    mov    ecx,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714c2     <main.main_Next+18>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x107              263                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It puts the number 263 (in hex `0x107`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x107`. `rip` was `0x7ff75eb714bd` and is now `0x7ff75eb714c2`. The instruction is 5 bytes long (`b9 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 98, line 107: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff75eb714c2 <main.main_Next+18>:    call   0x7ff75eb716a4 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714c7     <main.main_Next+23>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                  * r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                    * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x7ff75ec8b08c`. `r11` was `0x246` and is now `0x1`. `rip` was `0x7ff75eb714c2` and is now `0x7ff75eb714c7`. The instruction is 5 bytes long (`e8 dd 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 98, line 108: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff75eb714c7 <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714c9     <main.main_Next+25>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff75eb714c7` and is now `0x7ff75eb714c9`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 98, line 109: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff75eb714c9 <main.main_Next+25>:    je     0x7ff75eb714ef <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714ef     <main.main_Right>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff75eb714c9` and is now `0x7ff75eb714ef`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 98, line 116: `mov ecx, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff75eb714ef <main.main_Right>:    mov    ecx,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714f4     <main.main_Right+5>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It puts the number 262 (in hex `0x106`) into `ecx`. That fills 4 bytes. Before, `ecx` held 263 (in hex `0x107`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x107` and is now `0x106`. `rip` was `0x7ff75eb714ef` and is now `0x7ff75eb714f4`. The instruction is 5 bytes long (`b9 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 98, line 117: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff75eb714f4 <main.main_Right+5>:    call   0x7ff75eb716a4 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714f9     <main.main_Right+10>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff75eb714f4` and is now `0x7ff75eb714f9`. The instruction is 5 bytes long (`e8 ab 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 98, line 118: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff75eb714f9 <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714fb     <main.main_Right+12>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff75eb714f9` and is now `0x7ff75eb714fb`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 98, line 119: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff75eb714fb <main.main_Right+12>:    je     0x7ff75eb71521 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71521     <main.main_Fly>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff75eb714fb` and is now `0x7ff75eb71521`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 98, line 126: `mov ecx, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff75eb71521 <main.main_Fly>:    mov    ecx,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71526     <main.main_Fly+5>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It puts the number 265 (in hex `0x109`) into `ecx`. That fills 4 bytes. Before, `ecx` held 262 (in hex `0x106`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x106` and is now `0x109`. `rip` was `0x7ff75eb71521` and is now `0x7ff75eb71526`. The instruction is 5 bytes long (`b9 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 98, line 127: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff75eb71526 <main.main_Fly+5>:    call   0x7ff75eb716a4 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7152b     <main.main_Fly+10>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff75eb71526` and is now `0x7ff75eb7152b`. The instruction is 5 bytes long (`e8 79 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 98, line 128: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff75eb7152b <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7152d     <main.main_Fly+12>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff75eb7152b` and is now `0x7ff75eb7152d`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 98, line 129: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff75eb7152d <main.main_Fly+12>:    je     0x7ff75eb71577 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71577     <main.main_World>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff75eb7152d` and is now `0x7ff75eb71577`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 98, line 141: `mov r10, [Sector_List+List.items]`

*load address of the rooms*

```text
(gdb) x/i $rip
=> 0x7ff75eb71577 <main.main_World>:    mov    r10,QWORD PTR [rip+0x11cd7a]        # 0x7ff75ec8e2f8 <Sector_List+16>
(gdb) x/8xb 0x7ff75ec8e2f8
0x7ff75ec8e2f8 <Sector_List+16>:    0x10    0x12    0x9d    0x0a    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7157e     <main.main_World+7>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                  * r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/8xb 0x7ff75ec8e2f8
0x7ff75ec8e2f8 <Sector_List+16>:    0x10    0x12    0x9d    0x0a    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ec8e2f8`. It copies 8 bytes from the memory at `[Sector_List+List.items]` into `r10`. The number is 178065936 (in hex `0xa9d1210`). Before, `r10` held `0x7ff75ec8b08c`. That old number is gone now. The memory at `[Sector_List+List.items]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x7ff75ec8b08c` and is now `0xa9d1210`. `rip` was `0x7ff75eb71577` and is now `0x7ff75eb7157e`. The instruction is 7 bytes long (`4c 8b 15 7a cd 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ec8e2f8`: `10 12 9d 0a 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 178065936 (in hex `0xa9d1210`).

#### Step 34 of 98, line 142: `movss xmm0, [Door_Speed]`

*units in one second*

```text
(gdb) x/i $rip
=> 0x7ff75eb7157e <main.main_World+7>:    movss  xmm0,DWORD PTR [rip+0x119ad9]        # 0x7ff75ec8b05f <Door_Speed>
(gdb) x/4xb 0x7ff75ec8b05f
0x7ff75ec8b05f <Door_Speed>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71586     <main.main_World+15>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ec8b05f
0x7ff75ec8b05f <Door_Speed>:    0x00    0x00    0x20    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ec8b05f`. That is the place that we call `Door_Speed`. It copies one float, 4 bytes, from the memory at `[Door_Speed]` into `xmm0`. The number is 40. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff75eb7157e` and is now `0x7ff75eb71586`. The instruction is 8 bytes long (`f3 0f 10 05 d9 9a 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ec8b05f` (`Door_Speed`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 35 of 98, line 143: `mulss xmm0, [Step]`

*units in this picture*

```text
(gdb) x/i $rip
=> 0x7ff75eb71586 <main.main_World+15>:    mulss  xmm0,DWORD PTR [rip+0x317a82]        # 0x7ff75ee89010 <Step>
(gdb) x/4xb 0x7ff75ee89010
0x7ff75ee89010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7158e     <main.main_World+23>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee89010
0x7ff75ee89010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3f2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2aaaab, 0x0}, uint128 = 0x3f2aaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee89010`. It calculates with the lowest float of each register: 40 × 0.01666667 = 0.6666667. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb71586` and is now `0x7ff75eb7158e`. The instruction is 8 bytes long (`f3 0f 59 05 82 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ee89010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 36 of 98, line 144: `addss xmm0, [r10+DOOR_ROOM*Sector_size+Sector.ceiling]`

*add the height*

```text
(gdb) x/i $rip
=> 0x7ff75eb7158e <main.main_World+23>:    addss  xmm0,DWORD PTR [r10+0xac]
(gdb) x/4xb 0xa9d12bc
0xa9d12bc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71597     <main.main_World+32>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0xa9d12bc
0xa9d12bc:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3f2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2aaaab, 0x0}, uint128 = 0x3f2aaaab}
```

- **What:** First the processor works out the address. `r10` holds 178065936 (in hex `0xa9d1210`). It calculates `r10+0xac` and gets `0xa9d12bc`. It calculates with the lowest float of each register: 0.6666667 + 0 = 0.6666667. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb7158e` and is now `0x7ff75eb71597`. The instruction is 9 bytes long (`f3 41 0f 58 82 ac 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9d12bc`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 37 of 98, line 145: `minss xmm0, [Highest]`

*no higher than that*

```text
(gdb) x/i $rip
=> 0x7ff75eb71597 <main.main_World+32>:    minss  xmm0,DWORD PTR [rip+0x119abc]        # 0x7ff75ec8b05b <Highest>
(gdb) x/4xb 0x7ff75ec8b05b
0x7ff75ec8b05b <Highest>:    0x00    0x00    0xf0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7159f     <main.main_World+40>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ec8b05b
0x7ff75ec8b05b <Highest>:    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3f2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2aaaab, 0x0}, uint128 = 0x3f2aaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ec8b05b`. That is the place that we call `Highest`. It compares 0.6666667 and 120, and keeps the smaller one: 0.6666667.
- **Registers:**  `rip` was `0x7ff75eb71597` and is now `0x7ff75eb7159f`. The instruction is 8 bytes long (`f3 0f 5d 05 bc 9a 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ec8b05b` (`Highest`): `00 00 f0 42`. The lowest byte stands first. Reading does not change them. As a float that is 120.

#### Step 38 of 98, line 146: `movss [r10+DOOR_ROOM*Sector_size+Sector.ceiling], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff75eb7159f <main.main_World+40>:    movss  DWORD PTR [r10+0xac],xmm0
(gdb) x/4xb 0xa9d12bc
0xa9d12bc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb715a8     <main.main_World+49>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0xa9d12bc
0xa9d12bc:    0xab    0xaa    0x2a    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3f2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2aaaab, 0x0}, uint128 = 0x3f2aaaab}
```

- **What:** First the processor works out the address. `r10` holds 178065936 (in hex `0xa9d1210`). It calculates `r10+0xac` and gets `0xa9d12bc`. It copies one float, 4 bytes, from `xmm0` into the memory at `[r10+DOOR_ROOM*Sector_size+Sector.ceiling]`. The number is 0.6666667.
- **Registers:**  `rip` was `0x7ff75eb7159f` and is now `0x7ff75eb715a8`. The instruction is 9 bytes long (`f3 41 0f 11 82 ac 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0xa9d12bc` were `00 00 00 00` and are now `ab aa 2a 3f`. The lowest byte stands first. As a float that is 0.6666667.

#### Step 39 of 98, line 147: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x7ff75eb715a8 <main.main_World+49>:    call   0x7ff75eb745e0 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb715ad     <main.main_World+54>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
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
- **Registers:**  `rip` was `0x7ff75eb715a8` and is now `0x7ff75eb715ad`. The instruction is 5 bytes long (`e8 33 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 98, line 148: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff75eb715ad <main.main_World+54>:    call   0x7ff75eb749e2 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x9584b00          156781312            * rip    0x7ff75eb715b2     <main.main_World+59>
  rbx 0x7ff75ef03490     140700426450064      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9584bc0          156781504              r10 0xa9d1210          178065936              cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x0, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x0, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_double = {0x3f80003c, 0xc39a004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x9a, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_int64 = {0x3f80003c, 0xc39a004600000000}, uint128 = 0xc39a004600000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_double = {0x3f80003c, 0xc39a004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x9a, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_int64 = {0x3f80003c, 0xc39a004600000000}, uint128 = 0xc39a004600000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc3960046}, v2_double = {0x3f80003c, 0xc396004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x96, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc3960046}, v2_int64 = {0x3f80003c, 0xc396004600000000}, uint128 = 0xc396004600000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x9584bc0`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x9584b00`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x1` and is now `0x0`. `rip` was `0x7ff75eb715ad` and is now `0x7ff75eb715b2`. The instruction is 5 bytes long (`e8 30 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 98, line 149: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff75eb715b2 <main.main_World+59>:    call   0x7ff75eb750a7 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff75eefb048     140700426416200      * r8  0x961e8f0          157411568            * rip    0x7ff75eb715b7     <main.main_World+64>
  rbx 0x7ff75ef03490     140700426450064      * r9  0x961e8f0          157411568            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x96a4fe0          157962208              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xd7a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd7a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f0d7a, 0x0, 0x0, 0x0}, v2_double = {0xbf7f0d7a, 0x0}, v16_int8 = {0x7a, 0xd, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xd7a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f0d7a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f0d7a, 0x0}, uint128 = 0xbf7f0d7a}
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
- **Registers:**  `rax` was `0x0` and is now `0x7ff75eefb048`. `rcx` was `0x9584bc0` and is now `0xff`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x9584b00` and is now `0x961e8f0`. `r9` was `0x0` and is now `0x961e8f0`. `r10` was `0xa9d1210` and is now `0x96a4fe0`. `rip` was `0x7ff75eb715b2` and is now `0x7ff75eb715b7`. The instruction is 5 bytes long (`e8 f0 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 98, line 150: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff75eb715b7 <main.main_World+64>:    call   0x7ff75eb74a2e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x9588fc0          156798912            * rip    0x7ff75eb715bc     <main.main_World+69>
  rbx 0x7ff75ef03490     140700426450064      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x958a1d0          156803536            * r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x5ff9e0           6289888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80003c, 0x3f80003c, 0x0, 0x0}, v2_double = {0x3f80003c3f80003c, 0x0}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80003c, 0x3f80003c, 0x0, 0x0}, v2_int64 = {0x3f80003c3f80003c, 0x0}, uint128 = 0x3f80003c3f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff75eefb048` and is now `0x0`. `rcx` was `0xff` and is now `0x958a1d0`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x961e8f0` and is now `0x9588fc0`. `r9` was `0x961e8f0` and is now `0x0`. `r10` was `0x96a4fe0` and is now `0x4`. `r11` was `0x0` and is now `0x5ff9e0`. `rip` was `0x7ff75eb715b7` and is now `0x7ff75eb715bc`. The instruction is 5 bytes long (`e8 72 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 98, line 151: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff75eb715bc <main.main_World+69>:    call   0x7ff75eb738d4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff75eb715c1     <main.main_World+74>
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x6de240           7201344              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x2c3800           2897920                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x958a1d0` and is now `0x6de240`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x9588fc0` and is now `0x0`. `r10` was `0x4` and is now `0xc1f0`. `r11` was `0x5ff9e0` and is now `0x2c3800`. `rip` was `0x7ff75eb715bc` and is now `0x7ff75eb715c1`. The instruction is 5 bytes long (`e8 13 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 98, line 152: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff75eb715c1 <main.main_World+74>:    jmp    0x7ff75eb714b0 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff75eb714b0     <main.main_Next>
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x6de240           7201344                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x2c3800           2897920                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff75eb715c1` and is now `0x7ff75eb714b0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 98, line 103: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff75eb714b0 <main.main_Next>:    call   0x7ff75eb73895 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714b5     <main.main_Next+5>
  rbx 0x7ff75ef03490     140700426450064      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x6de240` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0xc1f0` and is now `0x0`. `r11` was `0x2c3800` and is now `0x246`. `rip` was `0x7ff75eb714b0` and is now `0x7ff75eb714b5`. The instruction is 5 bytes long (`e8 e0 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 45 of the 98 steps of `door`.** You find all of them in the extra book [57-walls.pdf](../textbook/steps/57-walls.pdf).

The other steps follow in [Week 82a](../WEEK082/WEEK082a.md).

---

## More Programs

The extra book [57-walls.pdf](../textbook/steps/57-walls.pdf) shows the steps of the other programs of this chapter, too: `broken` (38), `fixed` (38), `flicker` (99), `poster` (125).

[Back to Week 81](WEEK081.md)
