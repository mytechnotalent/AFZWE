# Week 66a: Every Line and Every Step in GDB

This is the second notebook of [Week 66](WEEK066.md), *A Window with raylib: Frames, Pixels and Coordinates*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `window.asm`: the source code

```nasm
;
; FILE: window.asm
;
; DESCRIPTION:
; Opens a window and writes a text into it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawText                                                 ; draws text
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "My first window", 0                                ; title of the window
Text:
  db        "Hello, window", 0                                  ; text in the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a window until somebody closes it.
;
; @details Each round of the loop draws one picture.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       ecx, WIDTH                                          ; load the width
  mov       edx, HEIGHT                                         ; load the height
  lea       r8, [Title]                                         ; load address of the title
  call      InitWindow                                          ; open the window
  mov       ecx, 60                                             ; 60 pictures per second
  call      SetTargetFPS                                        ; wait after each picture
.main_Next:
  call      WindowShouldClose                                   ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing                                        ; begin a new picture
  mov       ecx, NIGHT                                          ; load the color
  call      ClearBackground                                     ; fill the window
  lea       rcx, [Text]                                         ; load address of the text
  mov       edx, 180                                            ; column
  mov       r8d, 180                                            ; row
  mov       r9d, 40                                             ; size of the letters
  mov       dword [rsp+32], GREEN                               ; color
  call      DrawText                                            ; draw the text
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                    | **What it does**                                             |
| -------- | --------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`               | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern BeginDrawing`       | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 15       | `extern ClearBackground`    | `ClearBackground` is not in this file. The linker finds it in a library. |
| 16       | `extern CloseWindow`        | `CloseWindow` is not in this file. The linker finds it in a library. |
| 17       | `extern DrawText`           | `DrawText` is not in this file. The linker finds it in a library. |
| 18       | `extern EndDrawing`         | `EndDrawing` is not in this file. The linker finds it in a library. |
| 19       | `extern InitWindow`         | `InitWindow` is not in this file. The linker finds it in a library. |
| 20       | `extern SetTargetFPS`       | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 21       | `extern WindowShouldClose`  | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 23       | `global main`               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `WIDTH equ 640`             | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `HEIGHT equ 400`            | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `NIGHT equ 0xFF0E0C08`      | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `GREEN equ 0xFF88FF39`      | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 34       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 35       | `Title:`                    | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 36       | `db "My first window", 0`   | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 37       | `Text:`                     | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 38       | `db "Hello, window", 0`     | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 44       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 54       | `main:`                     | The function `main` begins here. What it does: Shows a window until somebody closes it. |
| 55       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 56       | `sub rsp, 56`               | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 57       | `mov ecx, WIDTH`            | It puts the number `WIDTH` (that is 640) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 58       | `mov edx, HEIGHT`           | It puts the number `HEIGHT` (that is 400) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 59       | `lea r8, [Title]`           | It works out the address of `Title` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `call InitWindow`           | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. |
| 61       | `mov ecx, 60`               | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 62       | `call SetTargetFPS`         | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. |
| 63       | `.main_Next:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 64       | `call WindowShouldClose`    | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. |
| 65       | `test al, al`               | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 66       | `jnz .main_Close`           | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 67       | `call BeginDrawing`         | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. |
| 68       | `mov ecx, NIGHT`            | It puts the number `NIGHT` (that is 0xFF0E0C08) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 69       | `call ClearBackground`      | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. |
| 70       | `lea rcx, [Text]`           | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `mov edx, 180`              | It puts the number 180 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 72       | `mov r8d, 180`              | It puts the number 180 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 73       | `mov r9d, 40`               | It puts the number 40 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 74       | `mov dword [rsp+32], GREEN` | It copies the number `GREEN` (that is 0xFF88FF39) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 75       | `call DrawText`             | It calls the function `DrawText`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawText`. When `DrawText` is done, its `ret` comes back to the next line. What `DrawText` does: draws text. |
| 76       | `call EndDrawing`           | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. |
| 77       | `jmp .main_Next`            | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 78       | `.main_Close:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 79       | `call CloseWindow`          | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. |
| 80       | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 81       | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 82       | `add rsp, 56`               | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 83       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `window` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK066
PS> nasm -f win64 window.asm
PS> gcc window.obj -o window.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> gdb -q .\window.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff60d7d1450 in main ()
(gdb) x/i $rip
=> 0x7ff60d7d1450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 66 window
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 28, line 56: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff60d7d1450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff60d8bea50     140694765955664        r8  0x79eac0           7989952              * rip    0x7ff60d7d1454     <main+4>
  rbx 0x7ff60d8be910     140694765955344        r9  0x78f4b8           7926968                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x91f6b981bd09     160488860269833        cs     0x33               51
  rdx 0x78e360           7922528                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60d8be910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff60d7d1450` and is now `0x7ff60d7d1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 28, line 57: `mov ecx, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff60d7d1454 <main+4>:    mov    ecx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ff60d8bea50     140694765955664        r8  0x79eac0           7989952              * rip    0x7ff60d7d1459     <main+9>
  rbx 0x7ff60d8be910     140694765955344        r9  0x78f4b8           7926968                eflags 0x206              [ PF IF ]
* rcx 0x280              640                    r10 0x91f6b981bd09     160488860269833        cs     0x33               51
  rdx 0x78e360           7922528                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60d8be910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number 640 (in hex `0x280`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x280`. `rip` was `0x7ff60d7d1454` and is now `0x7ff60d7d1459`. The instruction is 5 bytes long (`b9 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 28, line 58: `mov edx, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff60d7d1459 <main+9>:    mov    edx,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ff60d8bea50     140694765955664        r8  0x79eac0           7989952              * rip    0x7ff60d7d145e     <main+14>
  rbx 0x7ff60d8be910     140694765955344        r9  0x78f4b8           7926968                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0x91f6b981bd09     160488860269833        cs     0x33               51
* rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60d8be910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number 400 (in hex `0x190`) into `edx`. That fills 4 bytes. Before, `edx` held `0x78e360`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x78e360` and is now `0x190`. `rip` was `0x7ff60d7d1459` and is now `0x7ff60d7d145e`. The instruction is 5 bytes long (`ba 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 28, line 59: `lea r8, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff60d7d145e <main+14>:    lea    r8,[rip+0xa0b9b]        # 0x7ff60d872000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff60d8bea50     140694765955664      * r8  0x7ff60d872000     140694765641728      * rip    0x7ff60d7d1465     <main+21>
  rbx 0x7ff60d8be910     140694765955344        r9  0x78f4b8           7926968                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0x91f6b981bd09     160488860269833        cs     0x33               51
  rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60d8be910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60d872000` goes into `r8`. This is the address of `Title`.
- **Registers:**  `r8` was `0x79eac0` and is now `0x7ff60d872000`. `rip` was `0x7ff60d7d145e` and is now `0x7ff60d7d1465`. The instruction is 7 bytes long (`4c 8d 05 9b 0b 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 28, line 60: `call InitWindow`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff60d7d1465 <main+21>:    call   0x7ff60d7d14d0 <InitWindow>
(gdb) nexti
[New Thread 20164.0x5630]
[New Thread 20164.0x3d28]
[New Thread 20164.0x3a00]
[New Thread 20164.0x3480]
[Thread 20164.0x3480 exited with code 0]
[New Thread 20164.0x5650]
[New Thread 20164.0x1e28]
[New Thread 20164.0x465c]
[New Thread 20164.0x525c]
[Thread 20164.0x525c exited with code 0]
[Thread 20164.0x5650 exited with code 1]
[New Thread 20164.0x1414]
[New Thread 20164.0x3b90]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff60d7d146a     <main+26>
  rbx 0x7ff60d8be910     140694765955344      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x78dde6e5fd29f055 8709371129873690709  * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60d8be910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `InitWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff60d8bea50` and is now `0xf893a2eefb32555e`. `rcx` was `0x280` and is now `0x78dde6e5fd29f055`. `rdx` was `0x190` and is now `0x71c18690`. `r8` was `0x7ff60d872000` and is now `0xe3830d20`. `r9` was `0x78f4b8` and is now `0xbeeb8da01859f727`. `r10` was `0x91f6b981bd09` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff60d7d1465` and is now `0x7ff60d7d146a`. The instruction is 5 bytes long (`e8 66 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 28, line 61: `mov ecx, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x7ff60d7d146a <main+26>:    mov    ecx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff60d7d146f     <main+31>
  rbx 0x7ff60d8be910     140694765955344        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60d8be910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xfd29f055`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x7ff60d7d146a` and is now `0x7ff60d7d146f`. The instruction is 5 bytes long (`b9 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 28, line 62: `call SetTargetFPS`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x7ff60d7d146f <main+31>:    call   0x7ff60d7d1608 <SetTargetFPS>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff60d7d1474     <main.main_Next>
  rbx 0x7ff60d8be910     140694765955344        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60d8be910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `SetTargetFPS`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff60d7d146f` and is now `0x7ff60d7d1474`. The instruction is 5 bytes long (`e8 94 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 28, line 64: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff60d7d1474 <main.main_Next>:    call   0x7ff60d7d1545 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff60d7d1479     <main.main_Next+5>
  rbx 0x7ff60d8be910     140694765955344        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                   * r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60d8be910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x1`. `rip` was `0x7ff60d7d1474` and is now `0x7ff60d7d1479`. The instruction is 5 bytes long (`e8 cc 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 28, line 65: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff60d7d1479 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff60d7d147b     <main.main_Next+7>
  rbx 0x7ff60d8be910     140694765955344        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60d8be910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff60d7d1479` and is now `0x7ff60d7d147b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 28, line 66: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff60d7d147b <main.main_Next+7>:    jne    0x7ff60d7d14b8 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff60d7d147d     <main.main_Next+9>
  rbx 0x7ff60d8be910     140694765955344        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60d8be910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff60d7d147b` and is now `0x7ff60d7d147d`. The instruction is 2 bytes long (`75 3b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 28, line 67: `call BeginDrawing`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff60d7d147d <main.main_Next+9>:    call   0x7ff60d7eac60 <BeginDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x5ffd50           6290768              * r8  0x5ffcd0           6290640              * rip    0x7ff60d7d1482     <main.main_Next+14>
  rbx 0x7ff60d8be910     140694765955344      * r9  0x7ff60d8b6518     140694765921560      * eflags 0x206              [ PF IF ]
* rcx 0x5ffd50           6290768                r10 0x1                1                      cs     0x33               51
* rdx 0x5ffd10           6290704              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60d8be910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `BeginDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5ffd50`. `rcx` was `0x3c` and is now `0x5ffd50`. `rdx` was `0x71c18690` and is now `0x5ffd10`. `r8` was `0xe3830d20` and is now `0x5ffcd0`. `r9` was `0xbeeb8da01859f727` and is now `0x7ff60d8b6518`. `r11` was `0x94d049bb133111eb` and is now `0x5ac3750595`. `rip` was `0x7ff60d7d147d` and is now `0x7ff60d7d1482`. The instruction is 5 bytes long (`e8 de 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 28, line 68: `mov ecx, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff60d7d1482 <main.main_Next+14>:    mov    ecx,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x5ffd50           6290768                r8  0x5ffcd0           6290640              * rip    0x7ff60d7d1487     <main.main_Next+19>
  rbx 0x7ff60d8be910     140694765955344        r9  0x7ff60d8b6518     140694765921560        eflags 0x206              [ PF IF ]
* rcx 0xff0e0c08         4279110664             r10 0x1                1                      cs     0x33               51
  rdx 0x5ffd10           6290704                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff60d8be910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number `0xff0e0c08` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd50`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd50` and is now `0xff0e0c08`. `rip` was `0x7ff60d7d1482` and is now `0x7ff60d7d1487`. The instruction is 5 bytes long (`b9 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 28, line 69: `call ClearBackground`

*fill the window*

```text
(gdb) x/i $rip
=> 0x7ff60d7d1487 <main.main_Next+19>:    call   0x7ff60d7eabf0 <ClearBackground>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60d7d148c     <main.main_Next+24>
  rbx 0x7ff60d8be910     140694765955344      * r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x5ffdf0           6290928              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `ClearBackground`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5ffd50` and is now `0x0`. `rcx` was `0xff0e0c08` and is now `0x5ffdf0`. `rdx` was `0x5ffd10` and is now `0x0`. `r8` was `0x5ffcd0` and is now `0x7ffffffffffffffc`. `r9` was `0x7ff60d8b6518` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ac3750595` and is now `0x246`. `rip` was `0x7ff60d7d1487` and is now `0x7ff60d7d148c`. The instruction is 5 bytes long (`e8 64 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 28, line 70: `lea rcx, [Text]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff60d7d148c <main.main_Next+24>:    lea    rcx,[rip+0xa0b7d]        # 0x7ff60d872010 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60d7d1493     <main.main_Next+31>
  rbx 0x7ff60d8be910     140694765955344        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x7ff60d872010     140694765641744        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff60d872010` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdf0` and is now `0x7ff60d872010`. `rip` was `0x7ff60d7d148c` and is now `0x7ff60d7d1493`. The instruction is 7 bytes long (`48 8d 0d 7d 0b 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 28, line 71: `mov edx, 180`

*column*

```text
(gdb) x/i $rip
=> 0x7ff60d7d1493 <main.main_Next+31>:    mov    edx,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60d7d1498     <main.main_Next+36>
  rbx 0x7ff60d8be910     140694765955344        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff60d872010     140694765641744        r10 0x0                0                      cs     0x33               51
* rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number 180 (in hex `0xb4`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xb4`. `rip` was `0x7ff60d7d1493` and is now `0x7ff60d7d1498`. The instruction is 5 bytes long (`ba b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 28, line 72: `mov r8d, 180`

*row*

```text
(gdb) x/i $rip
=> 0x7ff60d7d1498 <main.main_Next+36>:    mov    r8d,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0xb4               180                  * rip    0x7ff60d7d149e     <main.main_Next+42>
  rbx 0x7ff60d8be910     140694765955344        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff60d872010     140694765641744        r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number 180 (in hex `0xb4`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xb4`. `rip` was `0x7ff60d7d1498` and is now `0x7ff60d7d149e`. The instruction is 6 bytes long (`41 b8 b4 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 28, line 73: `mov r9d, 40`

*size of the letters*

```text
(gdb) x/i $rip
=> 0x7ff60d7d149e <main.main_Next+42>:    mov    r9d,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xb4               180                  * rip    0x7ff60d7d14a4     <main.main_Next+48>
  rbx 0x7ff60d8be910     140694765955344      * r9  0x28               40                     eflags 0x202              [ IF ]
  rcx 0x7ff60d872010     140694765641744        r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It puts the number 40 (in hex `0x28`) into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x28`. `rip` was `0x7ff60d7d149e` and is now `0x7ff60d7d14a4`. The instruction is 6 bytes long (`41 b9 28 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 28, line 74: `mov dword [rsp+32], GREEN`

*color*

```text
(gdb) x/i $rip
=> 0x7ff60d7d14a4 <main.main_Next+48>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0xa0    0xfe    0x5f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xb4               180                  * rip    0x7ff60d7d14ac     <main.main_Next+56>
  rbx 0x7ff60d8be910     140694765955344        r9  0x28               40                     eflags 0x202              [ IF ]
  rcx 0x7ff60d872010     140694765641744        r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x39    0xff    0x88    0xff
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0x5ffea0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff60d7d14a4` and is now `0x7ff60d7d14ac`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `a0 fe 5f 00` and are now `39 ff 88 ff`. The lowest byte stands first. As a number that is `0xff88ff39` (with a sign that is -7798983).

#### Step 19 of 28, line 75: `call DrawText`

*draw the text*

```text
(gdb) x/i $rip
=> 0x7ff60d7d14ac <main.main_Next+56>:    call   0x7ff60d82aed0 <DrawText>
(gdb) nexti
(gdb) info registers
* rax 0x570              1392                 * r8  0x980daf0          159439600            * rip    0x7ff60d7d14b1     <main.main_Next+61>
  rbx 0x7ff60d8be910     140694765955344      * r9  0x980daf0          159439600            * eflags 0x206              [ PF IF ]
* rcx 0xab8ae20          179875360            * r10 0x9893fd0          159989712              cs     0x33               51
* rdx 0x0                0                    * r11 0x41200000         1092616192             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `DrawText`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x570`. `rcx` was `0x7ff60d872010` and is now `0xab8ae20`. `rdx` was `0xb4` and is now `0x0`. `r8` was `0xb4` and is now `0x980daf0`. `r9` was `0x28` and is now `0x980daf0`. `r10` was `0x0` and is now `0x9893fd0`. `r11` was `0x246` and is now `0x41200000`. `rip` was `0x7ff60d7d14ac` and is now `0x7ff60d7d14b1`. The instruction is 5 bytes long (`e8 1f 9a 05 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 28, line 76: `call EndDrawing`

*show the picture*

```text
(gdb) x/i $rip
=> 0x7ff60d7d14b1 <main.main_Next+61>:    call   0x7ff60d7d1559 <EndDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff60d7d14b6     <main.main_Next+66>
  rbx 0x7ff60d8be910     140694765955344      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7cd5c0           8181184              * r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                    * r11 0x393800           3749888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `EndDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x570` and is now `0x1`. `rcx` was `0xab8ae20` and is now `0x7cd5c0`. `r8` was `0x980daf0` and is now `0x0`. `r9` was `0x980daf0` and is now `0x0`. `r10` was `0x9893fd0` and is now `0xc1f0`. `r11` was `0x41200000` and is now `0x393800`. `rip` was `0x7ff60d7d14b1` and is now `0x7ff60d7d14b6`. The instruction is 5 bytes long (`e8 a3 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 28, line 77: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff60d7d14b6 <main.main_Next+66>:    jmp    0x7ff60d7d1474 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff60d7d1474     <main.main_Next>
  rbx 0x7ff60d8be910     140694765955344        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7cd5c0           8181184                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x393800           3749888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff60d7d14b6` and is now `0x7ff60d7d1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 28, line 64: `call WindowShouldClose`

*should the window close?*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 1` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff60d7d1474 <main.main_Next>:    call   0x7ff60d7d1545 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff60d7d1479     <main.main_Next+5>
  rbx 0x7ff60d8be910     140694765955344        r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x7cd5c0           8181184              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x393800           3749888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0xc1f0` and is now `0x2`. `rip` was `0x7ff60d7d1474` and is now `0x7ff60d7d1479`. The instruction is 5 bytes long (`e8 cc 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 28, line 65: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff60d7d1479 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff60d7d147b     <main.main_Next+7>
  rbx 0x7ff60d8be910     140694765955344        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7cd5c0           8181184                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x393800           3749888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** `test` looks at `al`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff60d7d1479` and is now `0x7ff60d7d147b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 28, line 66: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff60d7d147b <main.main_Next+7>:    jne    0x7ff60d7d14b8 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff60d7d14b8     <main.main_Close>
  rbx 0x7ff60d8be910     140694765955344        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7cd5c0           8181184                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x393800           3749888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff60d7d147b` and is now `0x7ff60d7d14b8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 28, line 79: `call CloseWindow`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff60d7d14b8 <main.main_Close>:    call   0x7ff60d7f2c10 <CloseWindow>
(gdb) nexti
[Thread 20164.0x3b90 exited with code 0]
[Thread 20164.0x1414 exited with code 1]
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60d7d14bd     <main.main_Pop_Regi…
  rbx 0x7ff60d8be910     140694765955344        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff60d87f6e3     140694765696739        cs     0x33               51
* rdx 0x7ff60d87f6e3     140694765696739      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000ff88ff39    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It calls a function that we did not write: `CloseWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x7cd5c0` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff60d87f6e3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff60d87f6e3`. `r11` was `0x393800` and is now `0x246`. `rip` was `0x7ff60d7d14b8` and is now `0x7ff60d7d14bd`. The instruction is 5 bytes long (`e8 53 17 02 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 28, line 81: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff60d7d14bd <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60d7d14bf     <main.main_Pop_Regi…
  rbx 0x7ff60d8be910     140694765955344        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff60d87f6e3     140694765696739        cs     0x33               51
  rdx 0x7ff60d87f6e3     140694765696739        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff60d8be910
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000ff88ff39    0x00007ff60d8be910
0x5ffe80:    0x0000000000000001    0x00007ff60d7d10c9
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff60d7d14bd` and is now `0x7ff60d7d14bf`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 28, line 82: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff60d7d14bf <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60d7d14c3     <main.main_Pop_Regi…
  rbx 0x7ff60d8be910     140694765955344        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff60d87f6e3     140694765696739        cs     0x33               51
  rdx 0x7ff60d87f6e3     140694765696739        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff60d7d10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff60d86f580    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff60d7d14bf` and is now `0x7ff60d7d14c3`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 28, line 83: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff60d7d14c3 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff60d7d10c9     <__tmainCRTStartup+…
  rbx 0x7ff60d8be910     140694765955344        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff60d87f6e3     140694765696739        cs     0x33               51
  rdx 0x7ff60d87f6e3     140694765696739        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x78e360           7922528                es     0x2b               43
  rbp 0x7ff60d8be918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x78def0           7921392                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff60d86f580
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/30xb 0x7ff60d872000
0x7ff60d872000 <__data_start__>:    0x4d    0x79    0x20    0x66    0x69    0x72    0x73    0x74
0x7ff60d872008 <__data_start__+8>:    0x20    0x77    0x69    0x6e    0x64    0x6f    0x77    0x00
0x7ff60d872010 <Text>:    0x48    0x65    0x6c    0x6c    0x6f    0x2c    0x20    0x77
0x7ff60d872018 <Text+8>:    0x69    0x6e    0x64    0x6f    0x77    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff60d7d10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff60d7d14c3` and is now `0x7ff60d7d10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 7d 0d f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `order.asm`: the source code

```nasm
;
; FILE: order.asm
;
; DESCRIPTION:
; Exercise: the lines of this program are mixed in the book.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Order", 0                                          ; title of the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws one green box in every picture.
;
; @details The order of the calls is always the same.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       ecx, WIDTH                                          ; load the width
  mov       edx, HEIGHT                                         ; load the height
  lea       r8, [Title]                                         ; load address of the title
  call      InitWindow                                          ; open the window
  mov       ecx, 60                                             ; 60 pictures per second
  call      SetTargetFPS                                        ; wait after each picture
.main_Next:
  call      WindowShouldClose                                   ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing                                        ; begin a new picture
  mov       ecx, NIGHT                                          ; load the color
  call      ClearBackground                                     ; fill the window
  mov       ecx, 270                                            ; left edge
  mov       edx, 150                                            ; top edge
  mov       r8d, 100                                            ; width
  mov       r9d, 100                                            ; height
  mov       dword [rsp+32], GREEN                               ; color
  call      DrawRectangle                                       ; draw the box
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                    | **What it does**                                             |
| -------- | --------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`               | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern BeginDrawing`       | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 15       | `extern ClearBackground`    | `ClearBackground` is not in this file. The linker finds it in a library. |
| 16       | `extern CloseWindow`        | `CloseWindow` is not in this file. The linker finds it in a library. |
| 17       | `extern DrawRectangle`      | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 18       | `extern EndDrawing`         | `EndDrawing` is not in this file. The linker finds it in a library. |
| 19       | `extern InitWindow`         | `InitWindow` is not in this file. The linker finds it in a library. |
| 20       | `extern SetTargetFPS`       | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 21       | `extern WindowShouldClose`  | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 23       | `global main`               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `WIDTH equ 640`             | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `HEIGHT equ 400`            | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `NIGHT equ 0xFF0E0C08`      | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `GREEN equ 0xFF88FF39`      | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 34       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 35       | `Title:`                    | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 36       | `db "Order", 0`             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 42       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 52       | `main:`                     | The function `main` begins here. What it does: Draws one green box in every picture. |
| 53       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 54       | `sub rsp, 56`               | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 55       | `mov ecx, WIDTH`            | It puts the number `WIDTH` (that is 640) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 56       | `mov edx, HEIGHT`           | It puts the number `HEIGHT` (that is 400) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 57       | `lea r8, [Title]`           | It works out the address of `Title` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `call InitWindow`           | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. |
| 59       | `mov ecx, 60`               | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 60       | `call SetTargetFPS`         | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. |
| 61       | `.main_Next:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 62       | `call WindowShouldClose`    | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. |
| 63       | `test al, al`               | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 64       | `jnz .main_Close`           | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 65       | `call BeginDrawing`         | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. |
| 66       | `mov ecx, NIGHT`            | It puts the number `NIGHT` (that is 0xFF0E0C08) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 67       | `call ClearBackground`      | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. |
| 68       | `mov ecx, 270`              | It puts the number 270 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 69       | `mov edx, 150`              | It puts the number 150 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 70       | `mov r8d, 100`              | It puts the number 100 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 71       | `mov r9d, 100`              | It puts the number 100 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 72       | `mov dword [rsp+32], GREEN` | It copies the number `GREEN` (that is 0xFF88FF39) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 73       | `call DrawRectangle`        | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 74       | `call EndDrawing`           | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. |
| 75       | `jmp .main_Next`            | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 76       | `.main_Close:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 77       | `call CloseWindow`          | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. |
| 78       | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 79       | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 80       | `add rsp, 56`               | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 81       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `order` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK066
PS> nasm -f win64 order.asm
PS> gcc order.obj -o order.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> gdb -q .\order.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6a3a81450 in main ()
(gdb) x/i $rip
=> 0x7ff6a3a81450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 66 order
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 28, line 54: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6a3a81450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a3b6ea50     140697285356112        r8  0x73eb10           7596816              * rip    0x7ff6a3a81454     <main+4>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x72f4b8           7533752                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2031ed1c2ba7     35398803532711         cs     0x33               51
  rdx 0x72e360           7529312                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a3b6e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff6a3a81450` and is now `0x7ff6a3a81454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 28, line 55: `mov ecx, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6a3a81454 <main+4>:    mov    ecx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a3b6ea50     140697285356112        r8  0x73eb10           7596816              * rip    0x7ff6a3a81459     <main+9>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x72f4b8           7533752                eflags 0x206              [ PF IF ]
* rcx 0x280              640                    r10 0x2031ed1c2ba7     35398803532711         cs     0x33               51
  rdx 0x72e360           7529312                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a3b6e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 640 (in hex `0x280`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x280`. `rip` was `0x7ff6a3a81454` and is now `0x7ff6a3a81459`. The instruction is 5 bytes long (`b9 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 28, line 56: `mov edx, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6a3a81459 <main+9>:    mov    edx,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a3b6ea50     140697285356112        r8  0x73eb10           7596816              * rip    0x7ff6a3a8145e     <main+14>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x72f4b8           7533752                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0x2031ed1c2ba7     35398803532711         cs     0x33               51
* rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a3b6e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 400 (in hex `0x190`) into `edx`. That fills 4 bytes. Before, `edx` held `0x72e360`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x72e360` and is now `0x190`. `rip` was `0x7ff6a3a81459` and is now `0x7ff6a3a8145e`. The instruction is 5 bytes long (`ba 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 28, line 57: `lea r8, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff6a3a8145e <main+14>:    lea    r8,[rip+0xa0b9b]        # 0x7ff6a3b22000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a3b6ea50     140697285356112      * r8  0x7ff6a3b22000     140697285042176      * rip    0x7ff6a3a81465     <main+21>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x72f4b8           7533752                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0x2031ed1c2ba7     35398803532711         cs     0x33               51
  rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a3b6e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6a3b22000` goes into `r8`. This is the address of `Title`.
- **Registers:**  `r8` was `0x73eb10` and is now `0x7ff6a3b22000`. `rip` was `0x7ff6a3a8145e` and is now `0x7ff6a3a81465`. The instruction is 7 bytes long (`4c 8d 05 9b 0b 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 28, line 58: `call InitWindow`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6a3a81465 <main+21>:    call   0x7ff6a3a814d0 <InitWindow>
(gdb) nexti
[New Thread 23496.0x2bb4]
[New Thread 23496.0x4c8]
[New Thread 23496.0xa4]
[New Thread 23496.0x2e28]
[Thread 23496.0x2e28 exited with code 0]
[New Thread 23496.0x65b4]
[New Thread 23496.0x179c]
[New Thread 23496.0x69a0]
[New Thread 23496.0x67a0]
[Thread 23496.0x67a0 exited with code 0]
[Thread 23496.0x65b4 exited with code 1]
[New Thread 23496.0x23e4]
[New Thread 23496.0x3270]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6a3a8146a     <main+26>
  rbx 0x7ff6a3b6e910     140697285355792      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x78dde6e5fd29f055 8709371129873690709  * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a3b6e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `InitWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6a3b6ea50` and is now `0xf893a2eefb32555e`. `rcx` was `0x280` and is now `0x78dde6e5fd29f055`. `rdx` was `0x190` and is now `0x71c18690`. `r8` was `0x7ff6a3b22000` and is now `0xe3830d20`. `r9` was `0x72f4b8` and is now `0xbeeb8da01859f727`. `r10` was `0x2031ed1c2ba7` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6a3a81465` and is now `0x7ff6a3a8146a`. The instruction is 5 bytes long (`e8 66 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 28, line 59: `mov ecx, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x7ff6a3a8146a <main+26>:    mov    ecx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6a3a8146f     <main+31>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a3b6e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xfd29f055`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x7ff6a3a8146a` and is now `0x7ff6a3a8146f`. The instruction is 5 bytes long (`b9 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 28, line 60: `call SetTargetFPS`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x7ff6a3a8146f <main+31>:    call   0x7ff6a3a81608 <SetTargetFPS>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6a3a81474     <main.main_Next>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a3b6e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `SetTargetFPS`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6a3a8146f` and is now `0x7ff6a3a81474`. The instruction is 5 bytes long (`e8 94 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 28, line 62: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6a3a81474 <main.main_Next>:    call   0x7ff6a3a81545 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6a3a81479     <main.main_Next+5>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                   * r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a3b6e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x1`. `rip` was `0x7ff6a3a81474` and is now `0x7ff6a3a81479`. The instruction is 5 bytes long (`e8 cc 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 28, line 63: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6a3a81479 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6a3a8147b     <main.main_Next+7>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a3b6e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6a3a81479` and is now `0x7ff6a3a8147b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 28, line 64: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6a3a8147b <main.main_Next+7>:    jne    0x7ff6a3a814b6 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6a3a8147d     <main.main_Next+9>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a3b6e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6a3a8147b` and is now `0x7ff6a3a8147d`. The instruction is 2 bytes long (`75 39`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 28, line 65: `call BeginDrawing`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6a3a8147d <main.main_Next+9>:    call   0x7ff6a3a9ac60 <BeginDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x5ffd50           6290768              * r8  0x5ffcd0           6290640              * rip    0x7ff6a3a81482     <main.main_Next+14>
  rbx 0x7ff6a3b6e910     140697285355792      * r9  0x7ff6a3b66518     140697285322008      * eflags 0x206              [ PF IF ]
* rcx 0x5ffd50           6290768                r10 0x1                1                      cs     0x33               51
* rdx 0x5ffd10           6290704              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a3b6e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `BeginDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5ffd50`. `rcx` was `0x3c` and is now `0x5ffd50`. `rdx` was `0x71c18690` and is now `0x5ffd10`. `r8` was `0xe3830d20` and is now `0x5ffcd0`. `r9` was `0xbeeb8da01859f727` and is now `0x7ff6a3b66518`. `r11` was `0x94d049bb133111eb` and is now `0x5ac3750595`. `rip` was `0x7ff6a3a8147d` and is now `0x7ff6a3a81482`. The instruction is 5 bytes long (`e8 de 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 28, line 66: `mov ecx, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6a3a81482 <main.main_Next+14>:    mov    ecx,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x5ffd50           6290768                r8  0x5ffcd0           6290640              * rip    0x7ff6a3a81487     <main.main_Next+19>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x7ff6a3b66518     140697285322008        eflags 0x206              [ PF IF ]
* rcx 0xff0e0c08         4279110664             r10 0x1                1                      cs     0x33               51
  rdx 0x5ffd10           6290704                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6a3b6e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number `0xff0e0c08` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd50`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd50` and is now `0xff0e0c08`. `rip` was `0x7ff6a3a81482` and is now `0x7ff6a3a81487`. The instruction is 5 bytes long (`b9 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 28, line 67: `call ClearBackground`

*fill the window*

```text
(gdb) x/i $rip
=> 0x7ff6a3a81487 <main.main_Next+19>:    call   0x7ff6a3a9abf0 <ClearBackground>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a3a8148c     <main.main_Next+24>
  rbx 0x7ff6a3b6e910     140697285355792      * r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x5ffdf0           6290928              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `ClearBackground`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5ffd50` and is now `0x0`. `rcx` was `0xff0e0c08` and is now `0x5ffdf0`. `rdx` was `0x5ffd10` and is now `0x0`. `r8` was `0x5ffcd0` and is now `0x7ffffffffffffffc`. `r9` was `0x7ff6a3b66518` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ac3750595` and is now `0x246`. `rip` was `0x7ff6a3a81487` and is now `0x7ff6a3a8148c`. The instruction is 5 bytes long (`e8 64 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 28, line 68: `mov ecx, 270`

*left edge*

```text
(gdb) x/i $rip
=> 0x7ff6a3a8148c <main.main_Next+24>:    mov    ecx,0x10e
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a3a81491     <main.main_Next+29>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x10e              270                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 270 (in hex `0x10e`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdf0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdf0` and is now `0x10e`. `rip` was `0x7ff6a3a8148c` and is now `0x7ff6a3a81491`. The instruction is 5 bytes long (`b9 0e 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 28, line 69: `mov edx, 150`

*top edge*

```text
(gdb) x/i $rip
=> 0x7ff6a3a81491 <main.main_Next+29>:    mov    edx,0x96
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a3a81496     <main.main_Next+34>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x10e              270                    r10 0x0                0                      cs     0x33               51
* rdx 0x96               150                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 150 (in hex `0x96`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x96`. `rip` was `0x7ff6a3a81491` and is now `0x7ff6a3a81496`. The instruction is 5 bytes long (`ba 96 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 28, line 70: `mov r8d, 100`

*width*

```text
(gdb) x/i $rip
=> 0x7ff6a3a81496 <main.main_Next+34>:    mov    r8d,0x64
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x64               100                  * rip    0x7ff6a3a8149c     <main.main_Next+40>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x10e              270                    r10 0x0                0                      cs     0x33               51
  rdx 0x96               150                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 100 (in hex `0x64`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x64`. `rip` was `0x7ff6a3a81496` and is now `0x7ff6a3a8149c`. The instruction is 6 bytes long (`41 b8 64 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 28, line 71: `mov r9d, 100`

*height*

```text
(gdb) x/i $rip
=> 0x7ff6a3a8149c <main.main_Next+40>:    mov    r9d,0x64
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff6a3a814a2     <main.main_Next+46>
  rbx 0x7ff6a3b6e910     140697285355792      * r9  0x64               100                    eflags 0x202              [ IF ]
  rcx 0x10e              270                    r10 0x0                0                      cs     0x33               51
  rdx 0x96               150                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It puts the number 100 (in hex `0x64`) into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x64`. `rip` was `0x7ff6a3a8149c` and is now `0x7ff6a3a814a2`. The instruction is 6 bytes long (`41 b9 64 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 28, line 72: `mov dword [rsp+32], GREEN`

*color*

```text
(gdb) x/i $rip
=> 0x7ff6a3a814a2 <main.main_Next+46>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0xa0    0xfe    0x5f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff6a3a814aa     <main.main_Next+54>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x64               100                    eflags 0x202              [ IF ]
  rcx 0x10e              270                    r10 0x0                0                      cs     0x33               51
  rdx 0x96               150                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x39    0xff    0x88    0xff
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0x5ffea0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6a3a814a2` and is now `0x7ff6a3a814aa`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `a0 fe 5f 00` and are now `39 ff 88 ff`. The lowest byte stands first. As a number that is `0xff88ff39` (with a sign that is -7798983).

#### Step 19 of 28, line 73: `call DrawRectangle`

*draw the box*

```text
(gdb) x/i $rip
=> 0x7ff6a3a814aa <main.main_Next+54>:    call   0x7ff6a3ac0610 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x957fcf0          156761328            * rip    0x7ff6a3a814af     <main.main_Next+59>
  rbx 0x7ff6a3b6e910     140697285355792      * r9  0x957fcf0          156761328            * eflags 0x206              [ PF IF ]
* rcx 0x7ff6a3b664c8     140697285321928      * r10 0x9635000          157503488              cs     0x33               51
* rdx 0x957fcf0          156761328              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x10e` and is now `0x7ff6a3b664c8`. `rdx` was `0x96` and is now `0x957fcf0`. `r8` was `0x64` and is now `0x957fcf0`. `r9` was `0x64` and is now `0x957fcf0`. `r10` was `0x0` and is now `0x9635000`. `rip` was `0x7ff6a3a814aa` and is now `0x7ff6a3a814af`. The instruction is 5 bytes long (`e8 61 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 28, line 74: `call EndDrawing`

*show the picture*

```text
(gdb) x/i $rip
=> 0x7ff6a3a814af <main.main_Next+59>:    call   0x7ff6a3a81559 <EndDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6a3a814b4     <main.main_Next+64>
  rbx 0x7ff6a3b6e910     140697285355792      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x768880           7768192              * r10 0x7ffd1197a720     140724898604832        cs     0x33               51
* rdx 0x0                0                    * r11 0x376800           3631104                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `EndDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6a3b664c8` and is now `0x768880`. `rdx` was `0x957fcf0` and is now `0x0`. `r8` was `0x957fcf0` and is now `0x0`. `r9` was `0x957fcf0` and is now `0x0`. `r10` was `0x9635000` and is now `0x7ffd1197a720`. `r11` was `0x246` and is now `0x376800`. `rip` was `0x7ff6a3a814af` and is now `0x7ff6a3a814b4`. The instruction is 5 bytes long (`e8 a5 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 28, line 75: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6a3a814b4 <main.main_Next+64>:    jmp    0x7ff6a3a81474 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6a3a81474     <main.main_Next>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x768880           7768192                r10 0x7ffd1197a720     140724898604832        cs     0x33               51
  rdx 0x0                0                      r11 0x376800           3631104                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6a3a814b4` and is now `0x7ff6a3a81474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 28, line 62: `call WindowShouldClose`

*should the window close?*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 1` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff6a3a81474 <main.main_Next>:    call   0x7ff6a3a81545 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6a3a81479     <main.main_Next+5>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x768880           7768192              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x376800           3631104                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x7ffd1197a720` and is now `0x2`. `rip` was `0x7ff6a3a81474` and is now `0x7ff6a3a81479`. The instruction is 5 bytes long (`e8 cc 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 28, line 63: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6a3a81479 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6a3a8147b     <main.main_Next+7>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x768880           7768192                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x376800           3631104                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** `test` looks at `al`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6a3a81479` and is now `0x7ff6a3a8147b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 28, line 64: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6a3a8147b <main.main_Next+7>:    jne    0x7ff6a3a814b6 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6a3a814b6     <main.main_Close>
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x768880           7768192                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x376800           3631104                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6a3a8147b` and is now `0x7ff6a3a814b6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 28, line 77: `call CloseWindow`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff6a3a814b6 <main.main_Close>:    call   0x7ff6a3aa2c10 <CloseWindow>
(gdb) nexti
[Thread 23496.0x3270 exited with code 0]
[Thread 23496.0x23e4 exited with code 1]
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a3a814bb     <main.main_Pop_Regi…
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff6a3b2f6e3     140697285097187        cs     0x33               51
* rdx 0x7ff6a3b2f6e3     140697285097187      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000ff88ff39    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It calls a function that we did not write: `CloseWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x768880` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff6a3b2f6e3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff6a3b2f6e3`. `r11` was `0x376800` and is now `0x246`. `rip` was `0x7ff6a3a814b6` and is now `0x7ff6a3a814bb`. The instruction is 5 bytes long (`e8 55 17 02 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 28, line 79: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6a3a814bb <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a3a814bd     <main.main_Pop_Regi…
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff6a3b2f6e3     140697285097187        cs     0x33               51
  rdx 0x7ff6a3b2f6e3     140697285097187        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6a3b6e910
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000ff88ff39    0x00007ff6a3b6e910
0x5ffe80:    0x0000000000000001    0x00007ff6a3a810c9
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6a3a814bb` and is now `0x7ff6a3a814bd`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 28, line 80: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6a3a814bd <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a3a814c1     <main.main_Pop_Regi…
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6a3b2f6e3     140697285097187        cs     0x33               51
  rdx 0x7ff6a3b2f6e3     140697285097187        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6a3a810c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6a3b1f580    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff6a3a814bd` and is now `0x7ff6a3a814c1`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 28, line 81: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6a3a814c1 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a3a810c9     <__tmainCRTStartup+…
  rbx 0x7ff6a3b6e910     140697285355792        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6a3b2f6e3     140697285097187        cs     0x33               51
  rdx 0x7ff6a3b2f6e3     140697285097187        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72e360           7529312                es     0x2b               43
  rbp 0x7ff6a3b6e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x72def0           7528176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6a3b1f580
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/6xb 0x7ff6a3b22000
0x7ff6a3b22000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6a3a810c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6a3a814c1` and is now `0x7ff6a3a810c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 a8 a3 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `house.asm`: the source code

```nasm
;
; FILE: house.asm
;
; DESCRIPTION:
; Draws a house out of simple shapes.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawCircle                                               ; draws a filled circle
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
RED                           equ 0xFF3C28E6                    ; warning red
GOLD                          equ 0xFF32BEFA                    ; warm yellow
GRAY                          equ 0xFF5A5446                    ; dark gray
WHITE                         equ 0xFFEEF0EB                    ; nearly white

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "House", 0                                          ; title of the window
Radius:
  dd        34.0                                                ; from the center to the edge

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a wall, a door, a window, the moon and the ground.
;
; @details What is drawn later covers what was drawn before.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       ecx, WIDTH                                          ; load the width
  mov       edx, HEIGHT                                         ; load the height
  lea       r8, [Title]                                         ; load address of the title
  call      InitWindow                                          ; open the window
  mov       ecx, 60                                             ; 60 pictures per second
  call      SetTargetFPS                                        ; wait after each picture
.main_Next:
  call      WindowShouldClose                                   ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing                                        ; begin a new picture
  mov       ecx, NIGHT                                          ; load the color
  call      ClearBackground                                     ; fill the window
  mov       ecx, 0                                              ; left edge
  mov       edx, 320                                            ; top edge
  mov       r8d, 640                                            ; width
  mov       r9d, 80                                             ; height
  mov       dword [rsp+32], GRAY                                ; the ground
  call      DrawRectangle                                       ; draw the box
  mov       ecx, 220                                            ; left edge
  mov       edx, 180                                            ; top edge
  mov       r8d, 200                                            ; width
  mov       r9d, 140                                            ; height
  mov       dword [rsp+32], RED                                 ; the wall
  call      DrawRectangle                                       ; draw the box
  mov       ecx, 250                                            ; left edge
  mov       edx, 240                                            ; top edge
  mov       r8d, 50                                             ; width
  mov       r9d, 80                                             ; height
  mov       dword [rsp+32], NIGHT                               ; the door
  call      DrawRectangle                                       ; draw the box
  mov       ecx, 340                                            ; left edge
  mov       edx, 210                                            ; top edge
  mov       r8d, 50                                             ; width
  mov       r9d, 40                                             ; height
  mov       dword [rsp+32], GOLD                                ; the window
  call      DrawRectangle                                       ; draw the box
  mov       ecx, 540                                            ; column of the center
  mov       edx, 80                                             ; row of the center
  movss     xmm2, [Radius]                                      ; place 3: a float
  mov       r9d, WHITE                                          ; place 4: the moon
  call      DrawCircle                                          ; draw the moon
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                    | **What it does**                                             |
| -------- | --------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`               | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern BeginDrawing`       | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 15       | `extern ClearBackground`    | `ClearBackground` is not in this file. The linker finds it in a library. |
| 16       | `extern CloseWindow`        | `CloseWindow` is not in this file. The linker finds it in a library. |
| 17       | `extern DrawCircle`         | `DrawCircle` is not in this file. The linker finds it in a library. |
| 18       | `extern DrawRectangle`      | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 19       | `extern EndDrawing`         | `EndDrawing` is not in this file. The linker finds it in a library. |
| 20       | `extern InitWindow`         | `InitWindow` is not in this file. The linker finds it in a library. |
| 21       | `extern SetTargetFPS`       | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 22       | `extern WindowShouldClose`  | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 24       | `global main`               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 26       | `WIDTH equ 640`             | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `HEIGHT equ 400`            | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `NIGHT equ 0xFF0E0C08`      | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `RED equ 0xFF3C28E6`        | It gives a number a name: `RED` means `0xFF3C28E6` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 30       | `GOLD equ 0xFF32BEFA`       | It gives a number a name: `GOLD` means `0xFF32BEFA` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 31       | `GRAY equ 0xFF5A5446`       | It gives a number a name: `GRAY` means `0xFF5A5446` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 32       | `WHITE equ 0xFFEEF0EB`      | It gives a number a name: `WHITE` means `0xFFEEF0EB` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 38       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 39       | `Title:`                    | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 40       | `db "House", 0`             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 41       | `Radius:`                   | A name for the memory that follows. In the code, `Radius` is the address of its first byte, and `[Radius]` is what lies there. |
| 42       | `dd 34.0`                   | It writes a number into memory. `dd` means 4 bytes for each number. |
| 48       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 58       | `main:`                     | The function `main` begins here. What it does: Draws a wall, a door, a window, the moon and the ground. |
| 59       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 60       | `sub rsp, 56`               | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 61       | `mov ecx, WIDTH`            | It puts the number `WIDTH` (that is 640) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 62       | `mov edx, HEIGHT`           | It puts the number `HEIGHT` (that is 400) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 63       | `lea r8, [Title]`           | It works out the address of `Title` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `call InitWindow`           | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. |
| 65       | `mov ecx, 60`               | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 66       | `call SetTargetFPS`         | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. |
| 67       | `.main_Next:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 68       | `call WindowShouldClose`    | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. |
| 69       | `test al, al`               | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 70       | `jnz .main_Close`           | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 71       | `call BeginDrawing`         | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. |
| 72       | `mov ecx, NIGHT`            | It puts the number `NIGHT` (that is 0xFF0E0C08) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 73       | `call ClearBackground`      | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. |
| 74       | `mov ecx, 0`                | It puts the number 0 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 75       | `mov edx, 320`              | It puts the number 320 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 76       | `mov r8d, 640`              | It puts the number 640 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 77       | `mov r9d, 80`               | It puts the number 80 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 78       | `mov dword [rsp+32], GRAY`  | It copies the number `GRAY` (that is 0xFF5A5446) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 79       | `call DrawRectangle`        | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 80       | `mov ecx, 220`              | It puts the number 220 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 81       | `mov edx, 180`              | It puts the number 180 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 82       | `mov r8d, 200`              | It puts the number 200 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 83       | `mov r9d, 140`              | It puts the number 140 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 84       | `mov dword [rsp+32], RED`   | It copies the number `RED` (that is 0xFF3C28E6) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 85       | `call DrawRectangle`        | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 86       | `mov ecx, 250`              | It puts the number 250 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 87       | `mov edx, 240`              | It puts the number 240 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 88       | `mov r8d, 50`               | It puts the number 50 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 89       | `mov r9d, 80`               | It puts the number 80 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 90       | `mov dword [rsp+32], NIGHT` | It copies the number `NIGHT` (that is 0xFF0E0C08) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 91       | `call DrawRectangle`        | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 92       | `mov ecx, 340`              | It puts the number 340 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 93       | `mov edx, 210`              | It puts the number 210 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 94       | `mov r8d, 50`               | It puts the number 50 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 95       | `mov r9d, 40`               | It puts the number 40 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 96       | `mov dword [rsp+32], GOLD`  | It copies the number `GOLD` (that is 0xFF32BEFA) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 97       | `call DrawRectangle`        | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 98       | `mov ecx, 540`              | It puts the number 540 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 99       | `mov edx, 80`               | It puts the number 80 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 100      | `movss xmm2, [Radius]`      | It reads a float (4 bytes) from the memory at the place that is called `Radius` into `xmm2`. The rest of `xmm2` becomes 0. No flag changes. |
| 101      | `mov r9d, WHITE`            | It puts the number `WHITE` (that is 0xFFEEF0EB) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 102      | `call DrawCircle`           | It calls the function `DrawCircle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawCircle`. When `DrawCircle` is done, its `ret` comes back to the next line. What `DrawCircle` does: draws a filled circle. |
| 103      | `call EndDrawing`           | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. |
| 104      | `jmp .main_Next`            | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 105      | `.main_Close:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 106      | `call CloseWindow`          | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. |
| 107      | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 108      | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 109      | `add rsp, 56`               | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 110      | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `house` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK066
PS> nasm -f win64 house.asm
PS> gcc house.obj -o house.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> gdb -q .\house.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6507c1450 in main ()
(gdb) x/i $rip
=> 0x7ff6507c1450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 66 house
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 51, line 60: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6507c1450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff6508aea50     140695889963600        r8  0x6ae800           7006208              * rip    0x7ff6507c1454     <main+4>
  rbx 0x7ff6508ae910     140695889963280        r9  0x6a9ba8           6986664                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x13122228aed6     20968603430614         cs     0x33               51
  rdx 0x6a8a50           6982224                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6508ae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff6507c1450` and is now `0x7ff6507c1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 51, line 61: `mov ecx, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6507c1454 <main+4>:    mov    ecx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ff6508aea50     140695889963600        r8  0x6ae800           7006208              * rip    0x7ff6507c1459     <main+9>
  rbx 0x7ff6508ae910     140695889963280        r9  0x6a9ba8           6986664                eflags 0x206              [ PF IF ]
* rcx 0x280              640                    r10 0x13122228aed6     20968603430614         cs     0x33               51
  rdx 0x6a8a50           6982224                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6508ae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 640 (in hex `0x280`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x280`. `rip` was `0x7ff6507c1454` and is now `0x7ff6507c1459`. The instruction is 5 bytes long (`b9 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 51, line 62: `mov edx, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6507c1459 <main+9>:    mov    edx,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ff6508aea50     140695889963600        r8  0x6ae800           7006208              * rip    0x7ff6507c145e     <main+14>
  rbx 0x7ff6508ae910     140695889963280        r9  0x6a9ba8           6986664                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0x13122228aed6     20968603430614         cs     0x33               51
* rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6508ae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 400 (in hex `0x190`) into `edx`. That fills 4 bytes. Before, `edx` held `0x6a8a50`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6a8a50` and is now `0x190`. `rip` was `0x7ff6507c1459` and is now `0x7ff6507c145e`. The instruction is 5 bytes long (`ba 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 51, line 63: `lea r8, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff6507c145e <main+14>:    lea    r8,[rip+0xa0b9b]        # 0x7ff650862000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6508aea50     140695889963600      * r8  0x7ff650862000     140695889649664      * rip    0x7ff6507c1465     <main+21>
  rbx 0x7ff6508ae910     140695889963280        r9  0x6a9ba8           6986664                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0x13122228aed6     20968603430614         cs     0x33               51
  rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6508ae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff650862000` goes into `r8`. This is the address of `Title`.
- **Registers:**  `r8` was `0x6ae800` and is now `0x7ff650862000`. `rip` was `0x7ff6507c145e` and is now `0x7ff6507c1465`. The instruction is 7 bytes long (`4c 8d 05 9b 0b 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 51, line 64: `call InitWindow`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6507c1465 <main+21>:    call   0x7ff6507c1550 <InitWindow>
(gdb) nexti
[New Thread 6480.0x3370]
[New Thread 6480.0x616c]
[New Thread 6480.0x44cc]
[New Thread 6480.0x3464]
[Thread 6480.0x3464 exited with code 0]
[New Thread 6480.0x654c]
[New Thread 6480.0x4288]
[New Thread 6480.0x69d8]
[New Thread 6480.0x4f20]
[Thread 6480.0x4f20 exited with code 0]
[Thread 6480.0x654c exited with code 1]
[New Thread 6480.0x81c]
[New Thread 6480.0x674c]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6507c146a     <main+26>
  rbx 0x7ff6508ae910     140695889963280      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x78dde6e5fd29f055 8709371129873690709  * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6508ae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x2, 0x0, 0x80, 0x0, 0x80, 0x0, 0x1, 0x0}, v8_half = {0x2, 0x0, 0x80, 0x0, 0x80, 0x0, 0x1, 0x0}, v4_float = {0x2, 0x80, 0x80, 0x1}, v2_double = {0x8000000002, 0x100000080}, v16_int8 = {0x2, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x1, 0x0, 0x0, 0x0}, v8_int16 = {0x2, 0x0, 0x80, 0x0, 0x80, 0x0, 0x1, 0x0}, v4_int32 = {0x2, 0x80, 0x80, 0x1}, v2_int64 = {0x8000000002, 0x100000080}, uint128 = 0x1000000800000008000000002}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `InitWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6508aea50` and is now `0xf893a2eefb32555e`. `rcx` was `0x280` and is now `0x78dde6e5fd29f055`. `rdx` was `0x190` and is now `0x71c18690`. `r8` was `0x7ff650862000` and is now `0xe3830d20`. `r9` was `0x6a9ba8` and is now `0xbeeb8da01859f727`. `r10` was `0x13122228aed6` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6507c1465` and is now `0x7ff6507c146a`. The instruction is 5 bytes long (`e8 e6 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 51, line 65: `mov ecx, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x7ff6507c146a <main+26>:    mov    ecx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6507c146f     <main+31>
  rbx 0x7ff6508ae910     140695889963280        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6508ae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 60 (in hex `0x3c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xfd29f055`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x7ff6507c146a` and is now `0x7ff6507c146f`. The instruction is 5 bytes long (`b9 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 51, line 66: `call SetTargetFPS`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x7ff6507c146f <main+31>:    call   0x7ff6507c1688 <SetTargetFPS>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6507c1474     <main.main_Next>
  rbx 0x7ff6508ae910     140695889963280        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6508ae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It calls a function that we did not write: `SetTargetFPS`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6507c146f` and is now `0x7ff6507c1474`. The instruction is 5 bytes long (`e8 14 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 51, line 68: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6507c1474 <main.main_Next>:    call   0x7ff6507c15c5 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6507c1479     <main.main_Next+5>
  rbx 0x7ff6508ae910     140695889963280        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                   * r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6508ae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x1`. `rip` was `0x7ff6507c1474` and is now `0x7ff6507c1479`. The instruction is 5 bytes long (`e8 4c 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 51, line 69: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6507c1479 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6507c147b     <main.main_Next+7>
  rbx 0x7ff6508ae910     140695889963280        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6508ae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6507c1479` and is now `0x7ff6507c147b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 51, line 70: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6507c147b <main.main_Next+7>:    jne    0x7ff6507c1543 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6507c1481     <main.main_Next+13>
  rbx 0x7ff6508ae910     140695889963280        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6508ae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6507c147b` and is now `0x7ff6507c1481`. The instruction is 6 bytes long (`0f 85 c2 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 51, line 71: `call BeginDrawing`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6507c1481 <main.main_Next+13>:    call   0x7ff6507dace0 <BeginDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x5ffd50           6290768              * r8  0x5ffcd0           6290640              * rip    0x7ff6507c1486     <main.main_Next+18>
  rbx 0x7ff6508ae910     140695889963280      * r9  0x7ff6508a6518     140695889929496      * eflags 0x206              [ PF IF ]
* rcx 0x5ffd50           6290768                r10 0x1                1                      cs     0x33               51
* rdx 0x5ffd10           6290704              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6508ae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f80000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f80000000000000, 0x0}, uint128 = 0x3f80000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `BeginDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5ffd50`. `rcx` was `0x3c` and is now `0x5ffd50`. `rdx` was `0x71c18690` and is now `0x5ffd10`. `r8` was `0xe3830d20` and is now `0x5ffcd0`. `r9` was `0xbeeb8da01859f727` and is now `0x7ff6508a6518`. `r11` was `0x94d049bb133111eb` and is now `0x5ac3750595`. `rip` was `0x7ff6507c1481` and is now `0x7ff6507c1486`. The instruction is 5 bytes long (`e8 5a 98 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 51, line 72: `mov ecx, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6507c1486 <main.main_Next+18>:    mov    ecx,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x5ffd50           6290768                r8  0x5ffcd0           6290640              * rip    0x7ff6507c148b     <main.main_Next+23>
  rbx 0x7ff6508ae910     140695889963280        r9  0x7ff6508a6518     140695889929496        eflags 0x206              [ PF IF ]
* rcx 0xff0e0c08         4279110664             r10 0x1                1                      cs     0x33               51
  rdx 0x5ffd10           6290704                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6508ae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number `0xff0e0c08` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd50`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd50` and is now `0xff0e0c08`. `rip` was `0x7ff6507c1486` and is now `0x7ff6507c148b`. The instruction is 5 bytes long (`b9 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 51, line 73: `call ClearBackground`

*fill the window*

```text
(gdb) x/i $rip
=> 0x7ff6507c148b <main.main_Next+23>:    call   0x7ff6507dac70 <ClearBackground>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6507c1490     <main.main_Next+28>
  rbx 0x7ff6508ae910     140695889963280      * r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x5ffdf0           6290928              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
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

- **What:** It calls a function that we did not write: `ClearBackground`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5ffd50` and is now `0x0`. `rcx` was `0xff0e0c08` and is now `0x5ffdf0`. `rdx` was `0x5ffd10` and is now `0x0`. `r8` was `0x5ffcd0` and is now `0x7ffffffffffffffc`. `r9` was `0x7ff6508a6518` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ac3750595` and is now `0x246`. `rip` was `0x7ff6507c148b` and is now `0x7ff6507c1490`. The instruction is 5 bytes long (`e8 e0 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 51, line 74: `mov ecx, 0`

*left edge*

```text
(gdb) x/i $rip
=> 0x7ff6507c1490 <main.main_Next+28>:    mov    ecx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6507c1495     <main.main_Next+33>
  rbx 0x7ff6508ae910     140695889963280        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number `0` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdf0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdf0` and is now `0x0`. `rip` was `0x7ff6507c1490` and is now `0x7ff6507c1495`. The instruction is 5 bytes long (`b9 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 51, line 75: `mov edx, 320`

*top edge*

```text
(gdb) x/i $rip
=> 0x7ff6507c1495 <main.main_Next+33>:    mov    edx,0x140
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6507c149a     <main.main_Next+38>
  rbx 0x7ff6508ae910     140695889963280        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
* rdx 0x140              320                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 320 (in hex `0x140`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x140`. `rip` was `0x7ff6507c1495` and is now `0x7ff6507c149a`. The instruction is 5 bytes long (`ba 40 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 51, line 76: `mov r8d, 640`

*width*

```text
(gdb) x/i $rip
=> 0x7ff6507c149a <main.main_Next+38>:    mov    r8d,0x280
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x280              640                  * rip    0x7ff6507c14a0     <main.main_Next+44>
  rbx 0x7ff6508ae910     140695889963280        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x140              320                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 640 (in hex `0x280`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x280`. `rip` was `0x7ff6507c149a` and is now `0x7ff6507c14a0`. The instruction is 6 bytes long (`41 b8 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 51, line 77: `mov r9d, 80`

*height*

```text
(gdb) x/i $rip
=> 0x7ff6507c14a0 <main.main_Next+44>:    mov    r9d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x280              640                  * rip    0x7ff6507c14a6     <main.main_Next+50>
  rbx 0x7ff6508ae910     140695889963280      * r9  0x50               80                     eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x140              320                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 80 (in hex `0x50`) into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x50`. `rip` was `0x7ff6507c14a0` and is now `0x7ff6507c14a6`. The instruction is 6 bytes long (`41 b9 50 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 51, line 78: `mov dword [rsp+32], GRAY`

*the ground*

```text
(gdb) x/i $rip
=> 0x7ff6507c14a6 <main.main_Next+50>:    mov    DWORD PTR [rsp+0x20],0xff5a5446
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0xa0    0xfe    0x5f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x280              640                  * rip    0x7ff6507c14ae     <main.main_Next+58>
  rbx 0x7ff6508ae910     140695889963280        r9  0x50               80                     eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x140              320                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff5a5446    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x46    0x54    0x5a    0xff
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff5a5446` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0x5ffea0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6507c14a6` and is now `0x7ff6507c14ae`. The instruction is 8 bytes long (`c7 44 24 20 46 54 5a ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `a0 fe 5f 00` and are now `46 54 5a ff`. The lowest byte stands first. As a number that is `0xff5a5446` (with a sign that is -10857402).

#### Step 19 of 51, line 79: `call DrawRectangle`

*draw the box*

```text
(gdb) x/i $rip
=> 0x7ff6507c14ae <main.main_Next+58>:    call   0x7ff650800690 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x968ca70          157862512            * rip    0x7ff6507c14b3     <main.main_Next+63>
  rbx 0x7ff6508ae910     140695889963280      * r9  0x968ca70          157862512            * eflags 0x206              [ PF IF ]
* rcx 0x7ff6508a64c8     140695889929416      * r10 0x973dfe0          158588896              cs     0x33               51
* rdx 0x968ca70          157862512              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff5a5446    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43a00000, 0x0, 0x0, 0x0}, v2_double = {0x43a00000, 0x0}, v16_int8 = {0x0, 0x0, 0xa0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43a00000, 0x0, 0x0, 0x0}, v2_int64 = {0x43a00000, 0x0}, uint128 = 0x43a00000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x50, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x50, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x50, 0x0, 0x0, 0x0}, v2_double = {0x50, 0x0}, v16_int8 = {0x50, 0x0 <repeats 15 times>}, v8_int16 = {0x50, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x50, 0x0, 0x0, 0x0}, v2_int64 = {0x50, 0x0}, uint128 = 0x50}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eb80000, 0x0, 0x0, 0x0}, v2_double = {0x3eb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3eb80000, 0x0}, uint128 = 0x3eb80000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x0` and is now `0x7ff6508a64c8`. `rdx` was `0x140` and is now `0x968ca70`. `r8` was `0x280` and is now `0x968ca70`. `r9` was `0x50` and is now `0x968ca70`. `r10` was `0x0` and is now `0x973dfe0`. `rip` was `0x7ff6507c14ae` and is now `0x7ff6507c14b3`. The instruction is 5 bytes long (`e8 dd f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 51, line 80: `mov ecx, 220`

*left edge*

```text
(gdb) x/i $rip
=> 0x7ff6507c14b3 <main.main_Next+63>:    mov    ecx,0xdc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x968ca70          157862512            * rip    0x7ff6507c14b8     <main.main_Next+68>
  rbx 0x7ff6508ae910     140695889963280        r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
* rcx 0xdc               220                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0x968ca70          157862512              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff5a5446    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 220 (in hex `0xdc`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x508a64c8`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff6508a64c8` and is now `0xdc`. `rip` was `0x7ff6507c14b3` and is now `0x7ff6507c14b8`. The instruction is 5 bytes long (`b9 dc 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 51, line 81: `mov edx, 180`

*top edge*

```text
(gdb) x/i $rip
=> 0x7ff6507c14b8 <main.main_Next+68>:    mov    edx,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x968ca70          157862512            * rip    0x7ff6507c14bd     <main.main_Next+73>
  rbx 0x7ff6508ae910     140695889963280        r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
  rcx 0xdc               220                    r10 0x973dfe0          158588896              cs     0x33               51
* rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff5a5446    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 180 (in hex `0xb4`) into `edx`. That fills 4 bytes. Before, `edx` held `0x968ca70`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x968ca70` and is now `0xb4`. `rip` was `0x7ff6507c14b8` and is now `0x7ff6507c14bd`. The instruction is 5 bytes long (`ba b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 51, line 82: `mov r8d, 200`

*width*

```text
(gdb) x/i $rip
=> 0x7ff6507c14bd <main.main_Next+73>:    mov    r8d,0xc8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0xc8               200                  * rip    0x7ff6507c14c3     <main.main_Next+79>
  rbx 0x7ff6508ae910     140695889963280        r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
  rcx 0xdc               220                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff5a5446    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 200 (in hex `0xc8`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x968ca70`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x968ca70` and is now `0xc8`. `rip` was `0x7ff6507c14bd` and is now `0x7ff6507c14c3`. The instruction is 6 bytes long (`41 b8 c8 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 51, line 83: `mov r9d, 140`

*height*

```text
(gdb) x/i $rip
=> 0x7ff6507c14c3 <main.main_Next+79>:    mov    r9d,0x8c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xc8               200                  * rip    0x7ff6507c14c9     <main.main_Next+85>
  rbx 0x7ff6508ae910     140695889963280      * r9  0x8c               140                    eflags 0x206              [ PF IF ]
  rcx 0xdc               220                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff5a5446    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 140 (in hex `0x8c`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x968ca70`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x968ca70` and is now `0x8c`. `rip` was `0x7ff6507c14c3` and is now `0x7ff6507c14c9`. The instruction is 6 bytes long (`41 b9 8c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 51, line 84: `mov dword [rsp+32], RED`

*the wall*

```text
(gdb) x/i $rip
=> 0x7ff6507c14c9 <main.main_Next+85>:    mov    DWORD PTR [rsp+0x20],0xff3c28e6
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x46    0x54    0x5a    0xff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xc8               200                  * rip    0x7ff6507c14d1     <main.main_Next+93>
  rbx 0x7ff6508ae910     140695889963280        r9  0x8c               140                    eflags 0x206              [ PF IF ]
  rcx 0xdc               220                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff3c28e6    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0xe6    0x28    0x3c    0xff
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff3c28e6` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0xff5a5446`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6507c14c9` and is now `0x7ff6507c14d1`. The instruction is 8 bytes long (`c7 44 24 20 e6 28 3c ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `46 54 5a ff` and are now `e6 28 3c ff`. The lowest byte stands first. As a number that is `0xff3c28e6` (with a sign that is -12834586).

#### Step 25 of 51, line 85: `call DrawRectangle`

*draw the box*

```text
(gdb) x/i $rip
=> 0x7ff6507c14d1 <main.main_Next+93>:    call   0x7ff650800690 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x968ca70          157862512            * rip    0x7ff6507c14d6     <main.main_Next+98>
  rbx 0x7ff6508ae910     140695889963280      * r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
* rcx 0x7ff6508a64c8     140695889929416        r10 0x973dfe0          158588896              cs     0x33               51
* rdx 0x968ca70          157862512              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff3c28e6    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x8c, 0x0, 0x0, 0x0}, v2_double = {0x8c, 0x0}, v16_int8 = {0x8c, 0x0 <repeats 15 times>}, v8_int16 = {0x8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x8c, 0x0, 0x0, 0x0}, v2_int64 = {0x8c, 0x0}, uint128 = 0x8c}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xdc` and is now `0x7ff6508a64c8`. `rdx` was `0xb4` and is now `0x968ca70`. `r8` was `0xc8` and is now `0x968ca70`. `r9` was `0x8c` and is now `0x968ca70`. `rip` was `0x7ff6507c14d1` and is now `0x7ff6507c14d6`. The instruction is 5 bytes long (`e8 ba f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 51, line 86: `mov ecx, 250`

*left edge*

```text
(gdb) x/i $rip
=> 0x7ff6507c14d6 <main.main_Next+98>:    mov    ecx,0xfa
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x968ca70          157862512            * rip    0x7ff6507c14db     <main.main_Next+103>
  rbx 0x7ff6508ae910     140695889963280        r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
* rcx 0xfa               250                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0x968ca70          157862512              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff3c28e6    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 250 (in hex `0xfa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x508a64c8`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff6508a64c8` and is now `0xfa`. `rip` was `0x7ff6507c14d6` and is now `0x7ff6507c14db`. The instruction is 5 bytes long (`b9 fa 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 51, line 87: `mov edx, 240`

*top edge*

```text
(gdb) x/i $rip
=> 0x7ff6507c14db <main.main_Next+103>:    mov    edx,0xf0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x968ca70          157862512            * rip    0x7ff6507c14e0     <main.main_Next+108>
  rbx 0x7ff6508ae910     140695889963280        r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
  rcx 0xfa               250                    r10 0x973dfe0          158588896              cs     0x33               51
* rdx 0xf0               240                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff3c28e6    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 240 (in hex `0xf0`) into `edx`. That fills 4 bytes. Before, `edx` held `0x968ca70`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x968ca70` and is now `0xf0`. `rip` was `0x7ff6507c14db` and is now `0x7ff6507c14e0`. The instruction is 5 bytes long (`ba f0 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 51, line 88: `mov r8d, 50`

*width*

```text
(gdb) x/i $rip
=> 0x7ff6507c14e0 <main.main_Next+108>:    mov    r8d,0x32
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x32               50                   * rip    0x7ff6507c14e6     <main.main_Next+114>
  rbx 0x7ff6508ae910     140695889963280        r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
  rcx 0xfa               250                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0xf0               240                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff3c28e6    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 50 (in hex `0x32`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x968ca70`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x968ca70` and is now `0x32`. `rip` was `0x7ff6507c14e0` and is now `0x7ff6507c14e6`. The instruction is 6 bytes long (`41 b8 32 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 51, line 89: `mov r9d, 80`

*height*

```text
(gdb) x/i $rip
=> 0x7ff6507c14e6 <main.main_Next+114>:    mov    r9d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x32               50                   * rip    0x7ff6507c14ec     <main.main_Next+120>
  rbx 0x7ff6508ae910     140695889963280      * r9  0x50               80                     eflags 0x206              [ PF IF ]
  rcx 0xfa               250                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0xf0               240                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff3c28e6    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 80 (in hex `0x50`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x968ca70`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x968ca70` and is now `0x50`. `rip` was `0x7ff6507c14e6` and is now `0x7ff6507c14ec`. The instruction is 6 bytes long (`41 b9 50 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 51, line 90: `mov dword [rsp+32], NIGHT`

*the door*

```text
(gdb) x/i $rip
=> 0x7ff6507c14ec <main.main_Next+120>:    mov    DWORD PTR [rsp+0x20],0xff0e0c08
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0xe6    0x28    0x3c    0xff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x32               50                   * rip    0x7ff6507c14f4     <main.main_Next+128>
  rbx 0x7ff6508ae910     140695889963280        r9  0x50               80                     eflags 0x206              [ PF IF ]
  rcx 0xfa               250                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0xf0               240                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff0e0c08    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x08    0x0c    0x0e    0xff
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff0e0c08` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0xff3c28e6`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6507c14ec` and is now `0x7ff6507c14f4`. The instruction is 8 bytes long (`c7 44 24 20 08 0c 0e ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `e6 28 3c ff` and are now `08 0c 0e ff`. The lowest byte stands first. As a number that is `0xff0e0c08` (with a sign that is -15856632).

#### Step 31 of 51, line 91: `call DrawRectangle`

*draw the box*

```text
(gdb) x/i $rip
=> 0x7ff6507c14f4 <main.main_Next+128>:    call   0x7ff650800690 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x968ca70          157862512            * rip    0x7ff6507c14f9     <main.main_Next+133>
  rbx 0x7ff6508ae910     140695889963280      * r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
* rcx 0x7ff6508a64c8     140695889929416        r10 0x973dfe0          158588896              cs     0x33               51
* rdx 0x968ca70          157862512              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff0e0c08    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff62b, 0x0}, v16_int8 = {0x2b, 0xf6, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff62b, 0x0}, uint128 = 0xbf7ff62b}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4370, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4370, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43700000, 0x0, 0x0, 0x0}, v2_double = {0x43700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4370, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43700000, 0x0, 0x0, 0x0}, v2_int64 = {0x43700000, 0x0}, uint128 = 0x43700000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x50, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x50, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x50, 0x0, 0x0, 0x0}, v2_double = {0x50, 0x0}, v16_int8 = {0x50, 0x0 <repeats 15 times>}, v8_int16 = {0x50, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x50, 0x0, 0x0, 0x0}, v2_int64 = {0x50, 0x0}, uint128 = 0x50}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xfa` and is now `0x7ff6508a64c8`. `rdx` was `0xf0` and is now `0x968ca70`. `r8` was `0x32` and is now `0x968ca70`. `r9` was `0x50` and is now `0x968ca70`. `rip` was `0x7ff6507c14f4` and is now `0x7ff6507c14f9`. The instruction is 5 bytes long (`e8 97 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 51, line 92: `mov ecx, 340`

*left edge*

```text
(gdb) x/i $rip
=> 0x7ff6507c14f9 <main.main_Next+133>:    mov    ecx,0x154
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x968ca70          157862512            * rip    0x7ff6507c14fe     <main.main_Next+138>
  rbx 0x7ff6508ae910     140695889963280        r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
* rcx 0x154              340                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0x968ca70          157862512              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff0e0c08    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 340 (in hex `0x154`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x508a64c8`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff6508a64c8` and is now `0x154`. `rip` was `0x7ff6507c14f9` and is now `0x7ff6507c14fe`. The instruction is 5 bytes long (`b9 54 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 51, line 93: `mov edx, 210`

*top edge*

```text
(gdb) x/i $rip
=> 0x7ff6507c14fe <main.main_Next+138>:    mov    edx,0xd2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x968ca70          157862512            * rip    0x7ff6507c1503     <main.main_Next+143>
  rbx 0x7ff6508ae910     140695889963280        r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
  rcx 0x154              340                    r10 0x973dfe0          158588896              cs     0x33               51
* rdx 0xd2               210                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff0e0c08    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 210 (in hex `0xd2`) into `edx`. That fills 4 bytes. Before, `edx` held `0x968ca70`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x968ca70` and is now `0xd2`. `rip` was `0x7ff6507c14fe` and is now `0x7ff6507c1503`. The instruction is 5 bytes long (`ba d2 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 51, line 94: `mov r8d, 50`

*width*

```text
(gdb) x/i $rip
=> 0x7ff6507c1503 <main.main_Next+143>:    mov    r8d,0x32
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x32               50                   * rip    0x7ff6507c1509     <main.main_Next+149>
  rbx 0x7ff6508ae910     140695889963280        r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
  rcx 0x154              340                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0xd2               210                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff0e0c08    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 50 (in hex `0x32`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x968ca70`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x968ca70` and is now `0x32`. `rip` was `0x7ff6507c1503` and is now `0x7ff6507c1509`. The instruction is 6 bytes long (`41 b8 32 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 51, line 95: `mov r9d, 40`

*height*

```text
(gdb) x/i $rip
=> 0x7ff6507c1509 <main.main_Next+149>:    mov    r9d,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x32               50                   * rip    0x7ff6507c150f     <main.main_Next+155>
  rbx 0x7ff6508ae910     140695889963280      * r9  0x28               40                     eflags 0x206              [ PF IF ]
  rcx 0x154              340                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0xd2               210                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff0e0c08    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 40 (in hex `0x28`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x968ca70`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x968ca70` and is now `0x28`. `rip` was `0x7ff6507c1509` and is now `0x7ff6507c150f`. The instruction is 6 bytes long (`41 b9 28 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 51, line 96: `mov dword [rsp+32], GOLD`

*the window*

```text
(gdb) x/i $rip
=> 0x7ff6507c150f <main.main_Next+155>:    mov    DWORD PTR [rsp+0x20],0xff32befa
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x08    0x0c    0x0e    0xff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x32               50                   * rip    0x7ff6507c1517     <main.main_Next+163>
  rbx 0x7ff6508ae910     140695889963280        r9  0x28               40                     eflags 0x206              [ PF IF ]
  rcx 0x154              340                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0xd2               210                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0xfa    0xbe    0x32    0xff
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff32befa` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0xff0e0c08`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6507c150f` and is now `0x7ff6507c1517`. The instruction is 8 bytes long (`c7 44 24 20 fa be 32 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `08 0c 0e ff` and are now `fa be 32 ff`. The lowest byte stands first. As a number that is `0xff32befa` (with a sign that is -13451526).

#### Step 37 of 51, line 97: `call DrawRectangle`

*draw the box*

```text
(gdb) x/i $rip
=> 0x7ff6507c1517 <main.main_Next+163>:    call   0x7ff650800690 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x968ca70          157862512            * rip    0x7ff6507c151c     <main.main_Next+168>
  rbx 0x7ff6508ae910     140695889963280      * r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
* rcx 0x7ff6508a64c8     140695889929416        r10 0x973dfe0          158588896              cs     0x33               51
* rdx 0x968ca70          157862512              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff2e4, 0x0}, v16_int8 = {0xe4, 0xf2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff2e4, 0x0}, uint128 = 0xbf7ff2e4}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4352, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4352, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43520000, 0x0, 0x0, 0x0}, v2_double = {0x43520000, 0x0}, v16_int8 = {0x0, 0x0, 0x52, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4352, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43520000, 0x0, 0x0, 0x0}, v2_int64 = {0x43520000, 0x0}, uint128 = 0x43520000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff62b, 0x0}, v16_int8 = {0x2b, 0xf6, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf62b, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff62b, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff62b, 0x0}, uint128 = 0xbf7ff62b}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x28, 0x0, 0x0, 0x0}, v2_double = {0x28, 0x0}, v16_int8 = {0x28, 0x0 <repeats 15 times>}, v8_int16 = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x28, 0x0, 0x0, 0x0}, v2_int64 = {0x28, 0x0}, uint128 = 0x28}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x154` and is now `0x7ff6508a64c8`. `rdx` was `0xd2` and is now `0x968ca70`. `r8` was `0x32` and is now `0x968ca70`. `r9` was `0x28` and is now `0x968ca70`. `rip` was `0x7ff6507c1517` and is now `0x7ff6507c151c`. The instruction is 5 bytes long (`e8 74 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 51, line 98: `mov ecx, 540`

*column of the center*

```text
(gdb) x/i $rip
=> 0x7ff6507c151c <main.main_Next+168>:    mov    ecx,0x21c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x968ca70          157862512            * rip    0x7ff6507c1521     <main.main_Next+173>
  rbx 0x7ff6508ae910     140695889963280        r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
* rcx 0x21c              540                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0x968ca70          157862512              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 540 (in hex `0x21c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x508a64c8`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff6508a64c8` and is now `0x21c`. `rip` was `0x7ff6507c151c` and is now `0x7ff6507c1521`. The instruction is 5 bytes long (`b9 1c 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 51, line 99: `mov edx, 80`

*row of the center*

```text
(gdb) x/i $rip
=> 0x7ff6507c1521 <main.main_Next+173>:    mov    edx,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x968ca70          157862512            * rip    0x7ff6507c1526     <main.main_Next+178>
  rbx 0x7ff6508ae910     140695889963280        r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
  rcx 0x21c              540                    r10 0x973dfe0          158588896              cs     0x33               51
* rdx 0x50               80                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number 80 (in hex `0x50`) into `edx`. That fills 4 bytes. Before, `edx` held `0x968ca70`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x968ca70` and is now `0x50`. `rip` was `0x7ff6507c1521` and is now `0x7ff6507c1526`. The instruction is 5 bytes long (`ba 50 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 51, line 100: `movss xmm2, [Radius]`

*place 3: a float*

```text
(gdb) x/i $rip
=> 0x7ff6507c1526 <main.main_Next+178>:    movss  xmm2,DWORD PTR [rip+0xa0ad8]        # 0x7ff650862006 <Radius>
(gdb) x/4xb 0x7ff650862006
0x7ff650862006 <Radius>:    0x00    0x00    0x08    0x42
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x968ca70          157862512            * rip    0x7ff6507c152e     <main.main_Next+186>
  rbx 0x7ff6508ae910     140695889963280        r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
  rcx 0x21c              540                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0x50               80                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/4xb 0x7ff650862006
0x7ff650862006 <Radius>:    0x00    0x00    0x08    0x42
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4208, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4208, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42080000, 0x0, 0x0, 0x0}, v2_double = {0x42080000, 0x0}, v16_int8 = {0x0, 0x0, 0x8, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4208, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42080000, 0x0, 0x0, 0x0}, v2_int64 = {0x42080000, 0x0}, uint128 = 0x42080000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff650862006`. That is the place that we call `Radius`. It copies one float, 4 bytes, from the memory at `[Radius]` into `xmm2`. The number is 34. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6507c1526` and is now `0x7ff6507c152e`. The instruction is 8 bytes long (`f3 0f 10 15 d8 0a 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff650862006` (`Radius`): `00 00 08 42`. The lowest byte stands first. Reading does not change them. As a float that is 34.

#### Step 41 of 51, line 101: `mov r9d, WHITE`

*place 4: the moon*

```text
(gdb) x/i $rip
=> 0x7ff6507c152e <main.main_Next+186>:    mov    r9d,0xffeef0eb
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x968ca70          157862512            * rip    0x7ff6507c1534     <main.main_Next+192>
  rbx 0x7ff6508ae910     140695889963280      * r9  0xffeef0eb         4293849323             eflags 0x206              [ PF IF ]
  rcx 0x21c              540                    r10 0x973dfe0          158588896              cs     0x33               51
  rdx 0x50               80                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It puts the number `0xffeef0eb` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x968ca70`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x968ca70` and is now `0xffeef0eb`. `rip` was `0x7ff6507c152e` and is now `0x7ff6507c1534`. The instruction is 6 bytes long (`41 b9 eb f0 ee ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 51, line 102: `call DrawCircle`

*draw the moon*

```text
(gdb) x/i $rip
=> 0x7ff6507c1534 <main.main_Next+192>:    call   0x7ff650803c30 <DrawCircle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x968ca70          157862512            * rip    0x7ff6507c1539     <main.main_Next+197>
  rbx 0x7ff6508ae910     140695889963280      * r9  0x968ca70          157862512              eflags 0x206              [ PF IF ]
* rcx 0x7ff6508a64c8     140695889929416        r10 0x973dfe0          158588896              cs     0x33               51
* rdx 0x968ca70          157862512              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_double = {0xbf7fef9d, 0x0}, v16_int8 = {0x9d, 0xef, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fef9d, 0x0}, uint128 = 0xbf7fef9d}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xbe1c, 0x4288, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbe1c, 0x4288, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4288be1c, 0x0, 0x0, 0x0}, v2_double = {0x4288be1c, 0x0}, v16_int8 = {0x1c, 0xbe, 0x88, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xbe1c, 0x4288, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4288be1c, 0x0, 0x0, 0x0}, v2_int64 = {0x4288be1c, 0x0}, uint128 = 0x4288be1c}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff2e4, 0x0}, v16_int8 = {0xe4, 0xf2, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf2e4, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff2e4, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff2e4, 0x0}, uint128 = 0xbf7ff2e4}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc000, 0xbc89, 0x4017, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0xbc89, 0x4017, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0x4017bc89, 0x0, 0x0}, v2_double = {0x4017bc89c0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x89, 0xbc, 0x17, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0xbc89, 0x4017, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0x4017bc89, 0x0, 0x0}, v2_int64 = {0x4017bc89c0000000, 0x0}, uint128 = 0x4017bc89c0000000}
```

- **What:** It calls a function that we did not write: `DrawCircle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x21c` and is now `0x7ff6508a64c8`. `rdx` was `0x50` and is now `0x968ca70`. `r9` was `0xffeef0eb` and is now `0x968ca70`. `rip` was `0x7ff6507c1534` and is now `0x7ff6507c1539`. The instruction is 5 bytes long (`e8 f7 26 04 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 51, line 103: `call EndDrawing`

*show the picture*

```text
(gdb) x/i $rip
=> 0x7ff6507c1539 <main.main_Next+197>:    call   0x7ff6507c15d9 <EndDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6507c153e     <main.main_Next+202>
  rbx 0x7ff6508ae910     140695889963280      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x6e3710           7223056              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x336800           3368960                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `EndDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6508a64c8` and is now `0x6e3710`. `rdx` was `0x968ca70` and is now `0x0`. `r8` was `0x968ca70` and is now `0x0`. `r9` was `0x968ca70` and is now `0x0`. `r10` was `0x973dfe0` and is now `0xc1f0`. `r11` was `0x246` and is now `0x336800`. `rip` was `0x7ff6507c1539` and is now `0x7ff6507c153e`. The instruction is 5 bytes long (`e8 9b 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 51, line 104: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6507c153e <main.main_Next+202>:    jmp    0x7ff6507c1474 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6507c1474     <main.main_Next>
  rbx 0x7ff6508ae910     140695889963280        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x6e3710           7223056                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x336800           3368960                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6507c153e` and is now `0x7ff6507c1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 51, line 68: `call WindowShouldClose`

*should the window close?*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 1` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff6507c1474 <main.main_Next>:    call   0x7ff6507c15c5 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6507c1479     <main.main_Next+5>
  rbx 0x7ff6508ae910     140695889963280        r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x6e3710           7223056              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x336800           3368960                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0xc1f0` and is now `0x2`. `rip` was `0x7ff6507c1474` and is now `0x7ff6507c1479`. The instruction is 5 bytes long (`e8 4c 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 51, line 69: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6507c1479 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6507c147b     <main.main_Next+7>
  rbx 0x7ff6508ae910     140695889963280        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x6e3710           7223056                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x336800           3368960                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** `test` looks at `al`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6507c1479` and is now `0x7ff6507c147b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 51, line 70: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6507c147b <main.main_Next+7>:    jne    0x7ff6507c1543 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6507c1543     <main.main_Close>
  rbx 0x7ff6508ae910     140695889963280        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x6e3710           7223056                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x336800           3368960                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6507c147b` and is now `0x7ff6507c1543`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 51, line 106: `call CloseWindow`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff6507c1543 <main.main_Close>:    call   0x7ff6507e2c90 <CloseWindow>
(gdb) nexti
[Thread 6480.0x674c exited with code 0]
[Thread 6480.0x81c exited with code 1]
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6507c1548     <main.main_Pop_Regi…
  rbx 0x7ff6508ae910     140695889963280        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff65086f6e3     140695889704675        cs     0x33               51
* rdx 0x7ff65086f6e3     140695889704675      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It calls a function that we did not write: `CloseWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x6e3710` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff65086f6e3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff65086f6e3`. `r11` was `0x336800` and is now `0x246`. `rip` was `0x7ff6507c1543` and is now `0x7ff6507c1548`. The instruction is 5 bytes long (`e8 48 17 02 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 51, line 108: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6507c1548 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6507c154a     <main.main_Pop_Regi…
  rbx 0x7ff6508ae910     140695889963280        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff65086f6e3     140695889704675        cs     0x33               51
  rdx 0x7ff65086f6e3     140695889704675        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6508ae910
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000ff32befa    0x00007ff6508ae910
0x5ffe80:    0x0000000000000001    0x00007ff6507c10c9
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6507c1548` and is now `0x7ff6507c154a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 51, line 109: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6507c154a <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6507c154e     <main.main_Pop_Regi…
  rbx 0x7ff6508ae910     140695889963280        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff65086f6e3     140695889704675        cs     0x33               51
  rdx 0x7ff65086f6e3     140695889704675        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6507c10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff65085f600    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff6507c154a` and is now `0x7ff6507c154e`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 51, line 110: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6507c154e <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6507c10c9     <__tmainCRTStartup+…
  rbx 0x7ff6508ae910     140695889963280        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff65086f6e3     140695889704675        cs     0x33               51
  rdx 0x7ff65086f6e3     140695889704675        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6a8a50           6982224                es     0x2b               43
  rbp 0x7ff6508ae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6a85e0           6981088                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff65085f600
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/10xb 0x7ff650862000
0x7ff650862000 <__data_start__>:    0x48    0x6f    0x75    0x73    0x65    0x00    0x00    0x00
0x7ff650862008 <Radius+2>:    0x08    0x42
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6507c10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6507c154e` and is now `0x7ff6507c10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 7c 50 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `colors.asm`: the source code

```nasm
;
; FILE: colors.asm
;
; DESCRIPTION:
; Mixes colors out of red, green and blue.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Colors", 0                                         ; title of the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws one column of one band.
;
; @details It uses the registers of main and goes to the next band.
;
; @param   ebx  brightness
; @param   r12d  color
; @param   r13d  number of the band
; @retval  r13d  number of the next band
;
Draw_Band:
.Draw_Band_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       ecx, [rbx+rbx+64]                                   ; every column has 2 pixels
  imul      edx, r13d, 80                                       ; every band has 80 pixels
  add       edx, 45                                             ; the first one begins here
  mov       r8d, 2                                              ; load the width
  mov       r9d, 70                                             ; load the height
  or        r12d, 0xFF000000                                    ; not transparent
  mov       [rsp+32], r12d                                      ; load the color
  call      DrawRectangle                                       ; draw the column
  inc       r13d                                                ; go to the next band
.Draw_Band_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws 256 columns, from black to a color.
;
; @details Four bands: red, green, blue and all three together.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  mov       ecx, WIDTH                                          ; load the width
  mov       edx, HEIGHT                                         ; load the height
  lea       r8, [Title]                                         ; load address of the title
  call      InitWindow                                          ; open the window
  mov       ecx, 60                                             ; 60 pictures per second
  call      SetTargetFPS                                        ; wait after each picture
  xor       r13d, r13d                                          ; begin with band 0
.main_Next:
  call      WindowShouldClose                                   ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing                                        ; begin a new picture
  mov       ecx, NIGHT                                          ; load the color
  call      ClearBackground                                     ; fill the window
  xor       ebx, ebx                                            ; begin with brightness 0
.main_Column:
  mov       r12d, ebx                                           ; red is the lowest byte
  call      Draw_Band                                           ; band 0
  mov       r12d, ebx                                           ; load the brightness
  shl       r12d, 8                                             ; green is byte 1
  call      Draw_Band                                           ; band 1
  mov       r12d, ebx                                           ; load the brightness
  shl       r12d, 16                                            ; blue is byte 2
  call      Draw_Band                                           ; band 2
  imul      r12d, ebx, 0x010101                                 ; the same in all three bytes
  call      Draw_Band                                           ; band 3
  xor       r13d, r13d                                          ; back to the first band
  inc       ebx                                                 ; a little brighter
  cmp       ebx, 256                                            ; compare with the count
  jl        .main_Column                                        ; repeat for all
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                     | **What it does**                                             |
| -------- | ---------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern BeginDrawing`        | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 15       | `extern ClearBackground`     | `ClearBackground` is not in this file. The linker finds it in a library. |
| 16       | `extern CloseWindow`         | `CloseWindow` is not in this file. The linker finds it in a library. |
| 17       | `extern DrawRectangle`       | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 18       | `extern EndDrawing`          | `EndDrawing` is not in this file. The linker finds it in a library. |
| 19       | `extern InitWindow`          | `InitWindow` is not in this file. The linker finds it in a library. |
| 20       | `extern SetTargetFPS`        | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 21       | `extern WindowShouldClose`   | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 23       | `global main`                | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `WIDTH equ 640`              | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `HEIGHT equ 400`             | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `NIGHT equ 0xFF0E0C08`       | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 33       | `section .data`              | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `Title:`                     | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 35       | `db "Colors", 0`             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 41       | `section .text`              | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 53       | `Draw_Band:`                 | The function `Draw_Band` begins here. What it does: Draws one column of one band. |
| 54       | `.Draw_Band_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Band_Push_Registers`. |
| 55       | `sub rsp, 56`                | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 56       | `lea ecx, [rbx+rbx+64]`      | It works out the address in `rbx` plus `rbx` plus 64 and puts this address into `ecx`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `imul edx, r13d, 80`         | It multiplies the number in `r13d` by 80 and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 58       | `add edx, 45`                | It adds the number 45 to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 59       | `mov r8d, 2`                 | It puts the number 2 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 60       | `mov r9d, 70`                | It puts the number 70 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 61       | `or r12d, 0xFF000000`        | It sets every bit of `r12d` to 1 where the number `0xFF000000` (4278190080) has a 1, and leaves the others alone. Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 62       | `mov [rsp+32], r12d`         | It copies the number in `r12d` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 63       | `call DrawRectangle`         | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 64       | `inc r13d`                   | It adds 1 to `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 65       | `.Draw_Band_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Band_Pop_Registers`. |
| 66       | `add rsp, 56`                | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 67       | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 77       | `main:`                      | The function `main` begins here. What it does: Draws 256 columns, from black to a color. |
| 78       | `.main_Push_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 79       | `push rbx`                   | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 80       | `push r12`                   | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 81       | `push r13`                   | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 82       | `sub rsp, 48`                | It makes `rsp` 48 smaller. That takes 48 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 83       | `mov ecx, WIDTH`             | It puts the number `WIDTH` (that is 640) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 84       | `mov edx, HEIGHT`            | It puts the number `HEIGHT` (that is 400) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 85       | `lea r8, [Title]`            | It works out the address of `Title` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 86       | `call InitWindow`            | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. |
| 87       | `mov ecx, 60`                | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 88       | `call SetTargetFPS`          | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. |
| 89       | `xor r13d, r13d`             | It compares `r13d` with itself, bit by bit. Equal bits give 0, so `r13d` becomes 0. This is the short way to write 0 into a register. Writing to `r13d` sets the upper half of `r13` to 0. ZF becomes 1. |
| 90       | `.main_Next:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 91       | `call WindowShouldClose`     | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. |
| 92       | `test al, al`                | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 93       | `jnz .main_Close`            | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 94       | `call BeginDrawing`          | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. |
| 95       | `mov ecx, NIGHT`             | It puts the number `NIGHT` (that is 0xFF0E0C08) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 96       | `call ClearBackground`       | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. |
| 97       | `xor ebx, ebx`               | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 98       | `.main_Column:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Column`. |
| 99       | `mov r12d, ebx`              | It copies the number in `ebx` into `r12d`. `ebx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 100      | `call Draw_Band`             | It calls the function `Draw_Band`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Band`. When `Draw_Band` is done, its `ret` comes back to the next line. What `Draw_Band` does: Draws one column of one band. |
| 101      | `mov r12d, ebx`              | It copies the number in `ebx` into `r12d`. `ebx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 102      | `shl r12d, 8`                | It moves all bits of `r12d` 8 places to the left. Zeros come in at the right. That is the same as multiplying by 256. Writing to `r12d` sets the upper half of `r12` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 103      | `call Draw_Band`             | It calls the function `Draw_Band`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Band`. When `Draw_Band` is done, its `ret` comes back to the next line. What `Draw_Band` does: Draws one column of one band. |
| 104      | `mov r12d, ebx`              | It copies the number in `ebx` into `r12d`. `ebx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 105      | `shl r12d, 16`               | It moves all bits of `r12d` 16 places to the left. Zeros come in at the right. That is the same as multiplying by 65536. Writing to `r12d` sets the upper half of `r12` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 106      | `call Draw_Band`             | It calls the function `Draw_Band`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Band`. When `Draw_Band` is done, its `ret` comes back to the next line. What `Draw_Band` does: Draws one column of one band. |
| 107      | `imul r12d, ebx, 0x010101`   | It multiplies the number in `ebx` by `0x010101` (65793) and puts the product into `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. CF and OF become 1 if the product does not fit. |
| 108      | `call Draw_Band`             | It calls the function `Draw_Band`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Band`. When `Draw_Band` is done, its `ret` comes back to the next line. What `Draw_Band` does: Draws one column of one band. |
| 109      | `xor r13d, r13d`             | It compares `r13d` with itself, bit by bit. Equal bits give 0, so `r13d` becomes 0. This is the short way to write 0 into a register. Writing to `r13d` sets the upper half of `r13` to 0. ZF becomes 1. |
| 110      | `inc ebx`                    | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 111      | `cmp ebx, 256`               | It compares the number in `ebx` (4 bytes) with the number 256. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 112      | `jl .main_Column`            | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Column`. If no, it simply goes on with the next line. |
| 113      | `call EndDrawing`            | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. |
| 114      | `jmp .main_Next`             | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 115      | `.main_Close:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 116      | `call CloseWindow`           | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. |
| 117      | `.main_Pop_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 118      | `xor eax, eax`               | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 119      | `add rsp, 48`                | It adds 48 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 120      | `pop r13`                    | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 121      | `pop r12`                    | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 122      | `pop rbx`                    | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 123      | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `colors` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK066
PS> nasm -f win64 colors.asm
PS> gcc colors.obj -o colors.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> gdb -q .\colors.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6b39c1484 in main ()
(gdb) x/i $rip
=> 0x7ff6b39c1484 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 66 colors
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 154, line 79: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1484 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b3aaea50     140697553005136        r8  0x70f900           7403776              * rip    0x7ff6b39c1485     <main+1>
  rbx 0x7ff6b3aae910     140697553004816        r9  0x709de8           7380456                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5c719dd0941b     101643048752155        cs     0x33               51
  rdx 0x708c90           7376016                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x708c90           7376016                es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6b3aae910    0x00007ff6b39c10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6b3a5f5c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6b3aae910` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6b39c1484` and is now `0x7ff6b39c1485`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `10 e9 aa b3 f6 7f 00 00`. As a number that is `0x7ff6b3aae910`.

#### Step 2 of 154, line 80: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1485 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b3aaea50     140697553005136        r8  0x70f900           7403776              * rip    0x7ff6b39c1487     <main+3>
  rbx 0x7ff6b3aae910     140697553004816        r9  0x709de8           7380456                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5c719dd0941b     101643048752155        cs     0x33               51
  rdx 0x708c90           7376016                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x708c90           7376016                es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6b3aae910
0x5ffe88:    0x00007ff6b39c10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6b3a5f5c0    0x00000000005ffedc
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff6b39c1485` and is now `0x7ff6b39c1487`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 154, line 81: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1487 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b3aaea50     140697553005136        r8  0x70f900           7403776              * rip    0x7ff6b39c1489     <main+5>
  rbx 0x7ff6b3aae910     140697553004816        r9  0x709de8           7380456                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5c719dd0941b     101643048752155        cs     0x33               51
  rdx 0x708c90           7376016                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x708c90           7376016                es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x0000000000708c90    0x0000000000000001
0x5ffe80:    0x00007ff6b3aae910    0x00007ff6b39c10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6b3a5f5c0
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 7376016 (in hex `0x708c90`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff6b39c1487` and is now `0x7ff6b39c1489`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `90 8c 70 00 00 00 00 00`. As a number that is 7376016 (in hex `0x708c90`).

#### Step 4 of 154, line 82: `sub rsp, 48`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1489 <main+5>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b3aaea50     140697553005136        r8  0x70f900           7403776              * rip    0x7ff6b39c148d     <main+9>
  rbx 0x7ff6b3aae910     140697553004816        r9  0x709de8           7380456              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5c719dd0941b     101643048752155        cs     0x33               51
  rdx 0x708c90           7376016                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x708c90           7376016                es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6291056 (in hex `0x5ffe70`). The processor calculates 6291056 − 48 = 6291008 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe40`. `rip` was `0x7ff6b39c1489` and is now `0x7ff6b39c148d`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 154, line 83: `mov ecx, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6b39c148d <main+9>:    mov    ecx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b3aaea50     140697553005136        r8  0x70f900           7403776              * rip    0x7ff6b39c1492     <main+14>
  rbx 0x7ff6b3aae910     140697553004816        r9  0x709de8           7380456                eflags 0x202              [ IF ]
* rcx 0x280              640                    r10 0x5c719dd0941b     101643048752155        cs     0x33               51
  rdx 0x708c90           7376016                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x708c90           7376016                es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 640 (in hex `0x280`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x280`. `rip` was `0x7ff6b39c148d` and is now `0x7ff6b39c1492`. The instruction is 5 bytes long (`b9 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 154, line 84: `mov edx, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1492 <main+14>:    mov    edx,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b3aaea50     140697553005136        r8  0x70f900           7403776              * rip    0x7ff6b39c1497     <main+19>
  rbx 0x7ff6b3aae910     140697553004816        r9  0x709de8           7380456                eflags 0x202              [ IF ]
  rcx 0x280              640                    r10 0x5c719dd0941b     101643048752155        cs     0x33               51
* rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x708c90           7376016                es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 400 (in hex `0x190`) into `edx`. That fills 4 bytes. Before, `edx` held `0x708c90`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x708c90` and is now `0x190`. `rip` was `0x7ff6b39c1492` and is now `0x7ff6b39c1497`. The instruction is 5 bytes long (`ba 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 154, line 85: `lea r8, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1497 <main+19>:    lea    r8,[rip+0xa0b62]        # 0x7ff6b3a62000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b3aaea50     140697553005136      * r8  0x7ff6b3a62000     140697552691200      * rip    0x7ff6b39c149e     <main+26>
  rbx 0x7ff6b3aae910     140697553004816        r9  0x709de8           7380456                eflags 0x202              [ IF ]
  rcx 0x280              640                    r10 0x5c719dd0941b     101643048752155        cs     0x33               51
  rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x708c90           7376016                es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6b3a62000` goes into `r8`. This is the address of `Title`.
- **Registers:**  `r8` was `0x70f900` and is now `0x7ff6b3a62000`. `rip` was `0x7ff6b39c1497` and is now `0x7ff6b39c149e`. The instruction is 7 bytes long (`4c 8d 05 62 0b 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 154, line 86: `call InitWindow`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6b39c149e <main+26>:    call   0x7ff6b39c1520 <InitWindow>
(gdb) nexti
[New Thread 4584.0x5884]
[New Thread 4584.0x5fa0]
[New Thread 4584.0x5e64]
[New Thread 4584.0x3bd8]
[Thread 4584.0x3bd8 exited with code 0]
[New Thread 4584.0x5d18]
[New Thread 4584.0x27e0]
[New Thread 4584.0x6194]
[New Thread 4584.0x5504]
[Thread 4584.0x5504 exited with code 0]
[Thread 4584.0x5d18 exited with code 1]
[New Thread 4584.0x6bb0]
[New Thread 4584.0x14f8]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6b39c14a3     <main+31>
  rbx 0x7ff6b3aae910     140697553004816      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x78dde6e5fd29f055 8709371129873690709  * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x708c90           7376016                es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `InitWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6b3aaea50` and is now `0xf893a2eefb32555e`. `rcx` was `0x280` and is now `0x78dde6e5fd29f055`. `rdx` was `0x190` and is now `0x71c18690`. `r8` was `0x7ff6b3a62000` and is now `0xe3830d20`. `r9` was `0x709de8` and is now `0xbeeb8da01859f727`. `r10` was `0x5c719dd0941b` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6b39c149e` and is now `0x7ff6b39c14a3`. The instruction is 5 bytes long (`e8 7d 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 154, line 87: `mov ecx, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14a3 <main+31>:    mov    ecx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6b39c14a8     <main+36>
  rbx 0x7ff6b3aae910     140697553004816        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x708c90           7376016                es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xfd29f055`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x7ff6b39c14a3` and is now `0x7ff6b39c14a8`. The instruction is 5 bytes long (`b9 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 154, line 88: `call SetTargetFPS`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14a8 <main+36>:    call   0x7ff6b39c1658 <SetTargetFPS>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6b39c14ad     <main+41>
  rbx 0x7ff6b3aae910     140697553004816        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x708c90           7376016                es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `SetTargetFPS`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6b39c14a8` and is now `0x7ff6b39c14ad`. The instruction is 5 bytes long (`e8 ab 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 154, line 89: `xor r13d, r13d`

*begin with band 0*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14ad <main+41>:    xor    r13d,r13d
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6b39c14b0     <main.main_Next>
  rbx 0x7ff6b3aae910     140697553004816        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r13d`. Before, it held 7376016 (in hex `0x708c90`).
- **Registers:**  `r13` was `0x708c90` and is now `0x0`. `rip` was `0x7ff6b39c14ad` and is now `0x7ff6b39c14b0`. The instruction is 3 bytes long (`45 31 ed`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 154, line 91: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14b0 <main.main_Next>:    call   0x7ff6b39c1595 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6b39c14b5     <main.main_Next+5>
  rbx 0x7ff6b3aae910     140697553004816        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                   * r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x1`. `rip` was `0x7ff6b39c14b0` and is now `0x7ff6b39c14b5`. The instruction is 5 bytes long (`e8 e0 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 154, line 92: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14b5 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6b39c14b7     <main.main_Next+7>
  rbx 0x7ff6b3aae910     140697553004816        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6b39c14b5` and is now `0x7ff6b39c14b7`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 154, line 93: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14b7 <main.main_Next+7>:    jne    0x7ff6b39c150a <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6b39c14b9     <main.main_Next+9>
  rbx 0x7ff6b3aae910     140697553004816        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6b39c14b7` and is now `0x7ff6b39c14b9`. The instruction is 2 bytes long (`75 51`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 154, line 94: `call BeginDrawing`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14b9 <main.main_Next+9>:    call   0x7ff6b39daca0 <BeginDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x5ffd40           6290752              * r8  0x5ffcc0           6290624              * rip    0x7ff6b39c14be     <main.main_Next+14>
  rbx 0x7ff6b3aae910     140697553004816      * r9  0x7ff6b3aa6518     140697552971032      * eflags 0x202              [ IF ]
* rcx 0x5ffd40           6290752                r10 0x1                1                      cs     0x33               51
* rdx 0x5ffd00           6290688              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `BeginDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5ffd40`. `rcx` was `0x3c` and is now `0x5ffd40`. `rdx` was `0x71c18690` and is now `0x5ffd00`. `r8` was `0xe3830d20` and is now `0x5ffcc0`. `r9` was `0xbeeb8da01859f727` and is now `0x7ff6b3aa6518`. `r11` was `0x94d049bb133111eb` and is now `0x5ac3750595`. `rip` was `0x7ff6b39c14b9` and is now `0x7ff6b39c14be`. The instruction is 5 bytes long (`e8 e2 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 154, line 95: `mov ecx, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14be <main.main_Next+14>:    mov    ecx,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x5ffd40           6290752                r8  0x5ffcc0           6290624              * rip    0x7ff6b39c14c3     <main.main_Next+19>
  rbx 0x7ff6b3aae910     140697553004816        r9  0x7ff6b3aa6518     140697552971032        eflags 0x202              [ IF ]
* rcx 0xff0e0c08         4279110664             r10 0x1                1                      cs     0x33               51
  rdx 0x5ffd00           6290688                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `0xff0e0c08` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd40`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd40` and is now `0xff0e0c08`. `rip` was `0x7ff6b39c14be` and is now `0x7ff6b39c14c3`. The instruction is 5 bytes long (`b9 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 154, line 96: `call ClearBackground`

*fill the window*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14c3 <main.main_Next+19>:    call   0x7ff6b39dac30 <ClearBackground>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b39c14c8     <main.main_Next+24>
  rbx 0x7ff6b3aae910     140697553004816      * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffde0           6290912              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `ClearBackground`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5ffd40` and is now `0x0`. `rcx` was `0xff0e0c08` and is now `0x5ffde0`. `rdx` was `0x5ffd00` and is now `0x0`. `r8` was `0x5ffcc0` and is now `0x7ffffffffffffffc`. `r9` was `0x7ff6b3aa6518` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ac3750595` and is now `0x246`. `rip` was `0x7ff6b39c14c3` and is now `0x7ff6b39c14c8`. The instruction is 5 bytes long (`e8 68 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 154, line 97: `xor ebx, ebx`

*begin with brightness 0*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14c8 <main.main_Next+24>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b39c14ca     <main.main_Column>
* rbx 0x0                0                      r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffde0           6290912                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0xb3aae910`.
- **Registers:**  `rbx` was `0x7ff6b3aae910` and is now `0x0`. `rip` was `0x7ff6b39c14c8` and is now `0x7ff6b39c14ca`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 154, line 99: `mov r12d, ebx`

*red is the lowest byte*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14ca <main.main_Column>:    mov    r12d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b39c14cd     <main.main_Column+3>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffde0           6290912                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r12d`. The number is `0`. Before, `r12d` held `1`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff6b39c14ca` and is now `0x7ff6b39c14cd`. The instruction is 3 bytes long (`41 89 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 154, line 100: `call Draw_Band`

*band 0*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14cd <main.main_Column+3>:    call   0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b39c1450     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffde0           6290912                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14d2    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b39c14d2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6b39c14cd` and is now `0x7ff6b39c1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `d2 14 9c b3 f6 7f 00 00`. As a number that is `0x7ff6b39c14d2`.

#### Step 21 of 154, line 55: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b39c1454     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x5ffde0           6290912                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x0000000000000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 56 = 6290944 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe00`. `rip` was `0x7ff6b39c1450` and is now `0x7ff6b39c1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 154, line 56: `lea ecx, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1454 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    ecx,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b39c1458     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x40               64                     r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x0000000000000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `rbx` holds `0`. The result 64 (in hex `0x40`) goes into `ecx`.
- **Registers:**  `rcx` was `0x5ffde0` and is now `0x40`. `rip` was `0x7ff6b39c1454` and is now `0x7ff6b39c1458`. The instruction is 4 bytes long (`8d 4c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 154, line 57: `imul edx, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1458 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   edx,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b39c145c     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x0000000000000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 0 × 80 = 0. The result goes into `edx`.
- **Registers:**  `rip` was `0x7ff6b39c1458` and is now `0x7ff6b39c145c`. The instruction is 4 bytes long (`41 6b d5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 154, line 58: `add edx, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145c <Draw_Band.Draw_Band_Push_Registers+12>:    add    edx,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b39c145f     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x0                0                      cs     0x33               51
* rdx 0x2d               45                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x0000000000000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `edx` held `0`. The processor calculates 0 + 45 = 45 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x2d`. `rip` was `0x7ff6b39c145c` and is now `0x7ff6b39c145f`. The instruction is 3 bytes long (`83 c2 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 154, line 59: `mov r8d, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    r8d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x2                2                    * rip    0x7ff6b39c1465     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x0                0                      cs     0x33               51
  rdx 0x2d               45                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x0000000000000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2`. `rip` was `0x7ff6b39c145f` and is now `0x7ff6b39c1465`. The instruction is 6 bytes long (`41 b8 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 154, line 60: `mov r9d, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1465 <Draw_Band.Draw_Band_Push_Registers+21>:    mov    r9d,0x46
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x2                2                    * rip    0x7ff6b39c146b     <Draw_Band.Draw_Ban…
  rbx 0x0                0                    * r9  0x46               70                     eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x0                0                      cs     0x33               51
  rdx 0x2d               45                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x0000000000000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x46`. `rip` was `0x7ff6b39c1465` and is now `0x7ff6b39c146b`. The instruction is 6 bytes long (`41 b9 46 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 154, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x7ff6b39c146b <Draw_Band.Draw_Band_Push_Registers+27>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x2                2                    * rip    0x7ff6b39c1472     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x46               70                   * eflags 0x286              [ PF SF IF ]
  rcx 0x40               64                     r10 0x0                0                      cs     0x33               51
  rdx 0x2d               45                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x0000000000000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0000 0000 0000 result = -16777216`
- **Registers:**  `r12` was `0x0` and is now `0xff000000`. `rip` was `0x7ff6b39c146b` and is now `0x7ff6b39c1472`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 154, line 62: `mov [rsp+32], r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1472 <Draw_Band.Draw_Band_Push_Registers+34>:    mov    DWORD PTR [rsp+0x20],r12d
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x2                2                    * rip    0x7ff6b39c1477     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x46               70                     eflags 0x286              [ PF SF IF ]
  rcx 0x40               64                     r10 0x0                0                      cs     0x33               51
  rdx 0x2d               45                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x00    0x00    0xff
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290944 (in hex `0x5ffe00`). It calculates `rsp+0x20` and gets `0x5ffe20`. It copies 4 bytes from `r12d` into the memory at `[rsp+32]`. The number is `0xff000000` (with a sign that is -16777216). Before, the memory at `[rsp+32]` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b39c1472` and is now `0x7ff6b39c1477`. The instruction is 5 bytes long (`44 89 64 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe20` were `00 00 00 00` and are now `00 00 00 ff`. The lowest byte stands first. As a number that is `0xff000000` (with a sign that is -16777216).

#### Step 29 of 154, line 63: `call DrawRectangle`

*draw the column*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1477 <Draw_Band.Draw_Band_Push_Registers+39>:    call   0x7ff6b3a00650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x9653850          157628496            * rip    0x7ff6b39c147c     <Draw_Band.Draw_Ban…
  rbx 0x0                0                    * r9  0x9653850          157628496            * eflags 0x202              [ IF ]
* rcx 0x7ff6b3aa64c8     140697552970952      * r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x40` and is now `0x7ff6b3aa64c8`. `rdx` was `0x2d` and is now `0x9653850`. `r8` was `0x2` and is now `0x9653850`. `r9` was `0x46` and is now `0x9653850`. `r10` was `0x0` and is now `0x96d9fb0`. `rip` was `0x7ff6b39c1477` and is now `0x7ff6b39c147c`. The instruction is 5 bytes long (`e8 d4 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 154, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147c <Draw_Band.Draw_Band_Push_Registers+44>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c147f     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                   * r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x7ff6b39c147c` and is now `0x7ff6b39c147f`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 154, line 66: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147f <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1483     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14d2    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6290944 (in hex `0x5ffe00`). The processor calculates 6290944 + 56 = 6291000 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe38`. `rip` was `0x7ff6b39c147f` and is now `0x7ff6b39c1483`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 32 of 154, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1483 <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14d2     <main.main_Column+8>
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b39c14d2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff6b39c1483` and is now `0x7ff6b39c14d2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `d2 14 9c b3 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 33 of 154, line 101: `mov r12d, ebx`

*load the brightness*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14d2 <main.main_Column+8>:    mov    r12d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14d5     <main.main_Column+1…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r12d`. The number is `0`. Before, `r12d` held `0xff000000`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xff000000` and is now `0x0`. `rip` was `0x7ff6b39c14d2` and is now `0x7ff6b39c14d5`. The instruction is 3 bytes long (`41 89 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 154, line 102: `shl r12d, 8`

*green is byte 1*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14d5 <main.main_Column+11>:    shl    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14d9     <main.main_Column+1…
  rbx 0x0                0                      r9  0x9653850          157628496            * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It moves all bits of `r12d` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x7ff6b39c14d5` and is now `0x7ff6b39c14d9`. The instruction is 4 bytes long (`41 c1 e4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 154, line 103: `call Draw_Band`

*band 1*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14d9 <main.main_Column+15>:    call   0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1450     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14de    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b39c14de`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6b39c14d9` and is now `0x7ff6b39c1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `de 14 9c b3 f6 7f 00 00`. As a number that is `0x7ff6b39c14de`.

#### Step 36 of 154, line 55: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1454     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496            * eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 56 = 6290944 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe00`. `rip` was `0x7ff6b39c1450` and is now `0x7ff6b39c1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 37 of 154, line 56: `lea ecx, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1454 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    ecx,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1458     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
* rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `rbx` holds `0`. The result 64 (in hex `0x40`) goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff6b3aa64c8` and is now `0x40`. `rip` was `0x7ff6b39c1454` and is now `0x7ff6b39c1458`. The instruction is 4 bytes long (`8d 4c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 154, line 57: `imul edx, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1458 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   edx,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145c     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x50               80                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 1 × 80 = 80. The result goes into `edx`.
- **Registers:**  `rdx` was `0x9653850` and is now `0x50`. `rip` was `0x7ff6b39c1458` and is now `0x7ff6b39c145c`. The instruction is 4 bytes long (`41 6b d5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 154, line 58: `add edx, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145c <Draw_Band.Draw_Band_Push_Registers+12>:    add    edx,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145f     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x7d               125                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `edx` held 80 (in hex `0x50`). The processor calculates 80 + 45 = 125 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x50` and is now `0x7d`. `rip` was `0x7ff6b39c145c` and is now `0x7ff6b39c145f`. The instruction is 3 bytes long (`83 c2 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 154, line 59: `mov r8d, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    r8d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x2                2                    * rip    0x7ff6b39c1465     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x7d               125                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9653850`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9653850` and is now `0x2`. `rip` was `0x7ff6b39c145f` and is now `0x7ff6b39c1465`. The instruction is 6 bytes long (`41 b8 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 154, line 60: `mov r9d, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1465 <Draw_Band.Draw_Band_Push_Registers+21>:    mov    r9d,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c146b     <Draw_Band.Draw_Ban…
  rbx 0x0                0                    * r9  0x46               70                     eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x7d               125                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9653850`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9653850` and is now `0x46`. `rip` was `0x7ff6b39c1465` and is now `0x7ff6b39c146b`. The instruction is 6 bytes long (`41 b9 46 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 154, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x7ff6b39c146b <Draw_Band.Draw_Band_Push_Registers+27>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1472     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x46               70                   * eflags 0x286              [ PF SF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x7d               125                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0000 0000 0000 result = -16777216`
- **Registers:**  `r12` was `0x0` and is now `0xff000000`. `rip` was `0x7ff6b39c146b` and is now `0x7ff6b39c1472`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 154, line 62: `mov [rsp+32], r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1472 <Draw_Band.Draw_Band_Push_Registers+34>:    mov    DWORD PTR [rsp+0x20],r12d
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x00    0x00    0xff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1477     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x46               70                     eflags 0x286              [ PF SF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x7d               125                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x00    0x00    0xff
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290944 (in hex `0x5ffe00`). It calculates `rsp+0x20` and gets `0x5ffe20`. It copies 4 bytes from `r12d` into the memory at `[rsp+32]`. The number is `0xff000000` (with a sign that is -16777216). The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b39c1472` and is now `0x7ff6b39c1477`. The instruction is 5 bytes long (`44 89 64 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe20`: `00 00 00 ff`. The same bytes stood there before, so nothing looks different.

#### Step 44 of 154, line 63: `call DrawRectangle`

*draw the column*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1477 <Draw_Band.Draw_Band_Push_Registers+39>:    call   0x7ff6b3a00650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x9653850          157628496            * rip    0x7ff6b39c147c     <Draw_Band.Draw_Ban…
  rbx 0x0                0                    * r9  0x9653850          157628496            * eflags 0x202              [ IF ]
* rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x40` and is now `0x7ff6b3aa64c8`. `rdx` was `0x7d` and is now `0x9653850`. `r8` was `0x2` and is now `0x9653850`. `r9` was `0x46` and is now `0x9653850`. `rip` was `0x7ff6b39c1477` and is now `0x7ff6b39c147c`. The instruction is 5 bytes long (`e8 d4 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 154, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147c <Draw_Band.Draw_Band_Push_Registers+44>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c147f     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                   * r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x7ff6b39c147c` and is now `0x7ff6b39c147f`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 154, line 66: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147f <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1483     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14de    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6290944 (in hex `0x5ffe00`). The processor calculates 6290944 + 56 = 6291000 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe38`. `rip` was `0x7ff6b39c147f` and is now `0x7ff6b39c1483`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 47 of 154, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1483 <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14de     <main.main_Column+2…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b39c14de`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff6b39c1483` and is now `0x7ff6b39c14de`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `de 14 9c b3 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

**This page shows the steps 1 to 47 of the 154 steps of `colors`.** You find all of them in the extra book [47-window.pdf](../textbook/steps/47-window.pdf).

The other steps follow in [Week 67a](../WEEK067/WEEK067a.md).

---

## More Programs

The extra book [47-window.pdf](../textbook/steps/47-window.pdf) shows the steps of the other programs of this chapter, too: `broken` (28), `fixed` (28), `flag` (40), `hud` (44), `stairs` (121), `target` (84).

[Back to Week 66](WEEK066.md)
