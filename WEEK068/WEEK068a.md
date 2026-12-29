# Week 68a: Every Line and Every Step in GDB

This is the second notebook of [Week 68](WEEK068.md), *Time, Keys and Movement: The Same Speed on Every Computer*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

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
extern GetFrameTime                                             ; gives the time of one picture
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
Left:
  dd        100.0                                               ; column of the box
Speed:
  dd        200.0                                               ; pixels per second

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a box to the right.
;
; @details The way is the speed times the time.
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
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  addss     xmm0, [Left]                                        ; add it to the place
  movss     [Left], xmm0                                        ; keep the place
  cvttss2si ecx, [Left]                                         ; column in whole pixels
  mov       edx, 180                                            ; row
  mov       r8d, 40                                             ; width
  mov       r9d, 40                                             ; height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw it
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
| 19       | `extern GetFrameTime`       | `GetFrameTime` is not in this file. The linker finds it in a library. |
| 20       | `extern InitWindow`         | `InitWindow` is not in this file. The linker finds it in a library. |
| 21       | `extern SetTargetFPS`       | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 22       | `extern WindowShouldClose`  | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 24       | `global main`               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 26       | `WIDTH equ 640`             | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `HEIGHT equ 400`            | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `NIGHT equ 0xFF0E0C08`      | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `GREEN equ 0xFF88FF39`      | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 35       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 36       | `Title:`                    | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 37       | `db "Order", 0`             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `Left:`                     | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 39       | `dd 100.0`                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 40       | `Speed:`                    | A name for the memory that follows. In the code, `Speed` is the address of its first byte, and `[Speed]` is what lies there. |
| 41       | `dd 200.0`                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 47       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 57       | `main:`                     | The function `main` begins here. What it does: Moves a box to the right. |
| 58       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 59       | `sub rsp, 56`               | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 60       | `mov ecx, WIDTH`            | It puts the number `WIDTH` (that is 640) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 61       | `mov edx, HEIGHT`           | It puts the number `HEIGHT` (that is 400) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 62       | `lea r8, [Title]`           | It works out the address of `Title` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `call InitWindow`           | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. |
| 64       | `mov ecx, 60`               | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 65       | `call SetTargetFPS`         | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. |
| 66       | `.main_Next:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 67       | `call WindowShouldClose`    | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. |
| 68       | `test al, al`               | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 69       | `jnz .main_Close`           | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 70       | `call BeginDrawing`         | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. |
| 71       | `mov ecx, NIGHT`            | It puts the number `NIGHT` (that is 0xFF0E0C08) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 72       | `call ClearBackground`      | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. |
| 73       | `call GetFrameTime`         | It calls the function `GetFrameTime`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `GetFrameTime`. When `GetFrameTime` is done, its `ret` comes back to the next line. What `GetFrameTime` does: gives the time of one picture. |
| 74       | `mulss xmm0, [Speed]`       | It multiplies `xmm0` by the number in memory at the place that is called `Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 75       | `addss xmm0, [Left]`        | It adds the number in memory at the place that is called `Left` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 76       | `movss [Left], xmm0`        | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Left`. No flag changes. |
| 77       | `cvttss2si ecx, [Left]`     | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the place that is called `Left` and puts the result into `ecx`. No flag changes. |
| 78       | `mov edx, 180`              | It puts the number 180 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 79       | `mov r8d, 40`               | It puts the number 40 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 80       | `mov r9d, 40`               | It puts the number 40 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 81       | `mov dword [rsp+32], GREEN` | It copies the number `GREEN` (that is 0xFF88FF39) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 82       | `call DrawRectangle`        | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 83       | `call EndDrawing`           | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. |
| 84       | `jmp .main_Next`            | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 85       | `.main_Close:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 86       | `call CloseWindow`          | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. |
| 87       | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 88       | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 89       | `add rsp, 56`               | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 90       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `order` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK068
PS> nasm -f win64 order.asm
PS> gcc order.obj -o order.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> gdb -q .\order.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6f0241450 in main ()
(gdb) x/i $rip
=> 0x7ff6f0241450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 68 order
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 47, line 59: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f0241450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f032ea50     140698568550992        r8  0x6df7a0           7206816              * rip    0x7ff6f0241454     <main+4>
  rbx 0x7ff6f032e910     140698568550672        r9  0x6d9d58           7183704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x726325e3ea97     125770163022487        cs     0x33               51
  rdx 0x6d8c00           7179264                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f032e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff6f0241450` and is now `0x7ff6f0241454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 47, line 60: `mov ecx, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6f0241454 <main+4>:    mov    ecx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f032ea50     140698568550992        r8  0x6df7a0           7206816              * rip    0x7ff6f0241459     <main+9>
  rbx 0x7ff6f032e910     140698568550672        r9  0x6d9d58           7183704                eflags 0x206              [ PF IF ]
* rcx 0x280              640                    r10 0x726325e3ea97     125770163022487        cs     0x33               51
  rdx 0x6d8c00           7179264                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f032e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 640 (in hex `0x280`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x280`. `rip` was `0x7ff6f0241454` and is now `0x7ff6f0241459`. The instruction is 5 bytes long (`b9 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 47, line 61: `mov edx, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6f0241459 <main+9>:    mov    edx,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f032ea50     140698568550992        r8  0x6df7a0           7206816              * rip    0x7ff6f024145e     <main+14>
  rbx 0x7ff6f032e910     140698568550672        r9  0x6d9d58           7183704                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0x726325e3ea97     125770163022487        cs     0x33               51
* rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f032e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 400 (in hex `0x190`) into `edx`. That fills 4 bytes. Before, `edx` held `0x6d8c00`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6d8c00` and is now `0x190`. `rip` was `0x7ff6f0241459` and is now `0x7ff6f024145e`. The instruction is 5 bytes long (`ba 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 47, line 62: `lea r8, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff6f024145e <main+14>:    lea    r8,[rip+0xa0b9b]        # 0x7ff6f02e2000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f032ea50     140698568550992      * r8  0x7ff6f02e2000     140698568237056      * rip    0x7ff6f0241465     <main+21>
  rbx 0x7ff6f032e910     140698568550672        r9  0x6d9d58           7183704                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0x726325e3ea97     125770163022487        cs     0x33               51
  rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f032e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6f02e2000` goes into `r8`. This is the address of `Title`.
- **Registers:**  `r8` was `0x6df7a0` and is now `0x7ff6f02e2000`. `rip` was `0x7ff6f024145e` and is now `0x7ff6f0241465`. The instruction is 7 bytes long (`4c 8d 05 9b 0b 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 47, line 63: `call InitWindow`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6f0241465 <main+21>:    call   0x7ff6f02414f0 <InitWindow>
(gdb) nexti
[New Thread 15048.0x5f74]
[New Thread 15048.0x2398]
[New Thread 15048.0x5134]
[New Thread 15048.0x6198]
[Thread 15048.0x6198 exited with code 0]
[New Thread 15048.0x5fa4]
[New Thread 15048.0x343c]
[New Thread 15048.0xcf4]
[New Thread 15048.0x6880]
[Thread 15048.0x6880 exited with code 0]
[Thread 15048.0x5fa4 exited with code 1]
[New Thread 15048.0x4960]
[New Thread 15048.0x4fe8]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6f024146a     <main+26>
  rbx 0x7ff6f032e910     140698568550672      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x78dde6e5fd29f055 8709371129873690709  * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f032e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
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
- **Registers:**  `rax` was `0x7ff6f032ea50` and is now `0xf893a2eefb32555e`. `rcx` was `0x280` and is now `0x78dde6e5fd29f055`. `rdx` was `0x190` and is now `0x71c18690`. `r8` was `0x7ff6f02e2000` and is now `0xe3830d20`. `r9` was `0x6d9d58` and is now `0xbeeb8da01859f727`. `r10` was `0x726325e3ea97` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6f0241465` and is now `0x7ff6f024146a`. The instruction is 5 bytes long (`e8 86 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 47, line 64: `mov ecx, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x7ff6f024146a <main+26>:    mov    ecx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6f024146f     <main+31>
  rbx 0x7ff6f032e910     140698568550672        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f032e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 60 (in hex `0x3c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xfd29f055`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x7ff6f024146a` and is now `0x7ff6f024146f`. The instruction is 5 bytes long (`b9 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 47, line 65: `call SetTargetFPS`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x7ff6f024146f <main+31>:    call   0x7ff6f0241628 <SetTargetFPS>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6f0241474     <main.main_Next>
  rbx 0x7ff6f032e910     140698568550672        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f032e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It calls a function that we did not write: `SetTargetFPS`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6f024146f` and is now `0x7ff6f0241474`. The instruction is 5 bytes long (`e8 b4 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 47, line 67: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6f0241474 <main.main_Next>:    call   0x7ff6f0241565 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6f0241479     <main.main_Next+5>
  rbx 0x7ff6f032e910     140698568550672        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x3c               60                   * r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f032e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x1`. `rip` was `0x7ff6f0241474` and is now `0x7ff6f0241479`. The instruction is 5 bytes long (`e8 ec 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 47, line 68: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6f0241479 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6f024147b     <main.main_Next+7>
  rbx 0x7ff6f032e910     140698568550672        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f032e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6f0241479` and is now `0x7ff6f024147b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 47, line 69: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6f024147b <main.main_Next+7>:    jne    0x7ff6f02414d6 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6f024147d     <main.main_Next+9>
  rbx 0x7ff6f032e910     140698568550672        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f032e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6f024147b` and is now `0x7ff6f024147d`. The instruction is 2 bytes long (`75 59`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 47, line 70: `call BeginDrawing`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6f024147d <main.main_Next+9>:    call   0x7ff6f025ac60 <BeginDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x5ffd50           6290768              * r8  0x5ffcd0           6290640              * rip    0x7ff6f0241482     <main.main_Next+14>
  rbx 0x7ff6f032e910     140698568550672      * r9  0x7ff6f0326518     140698568516888      * eflags 0x206              [ PF IF ]
* rcx 0x5ffd50           6290768                r10 0x1                1                      cs     0x33               51
* rdx 0x5ffd10           6290704              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f032e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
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
- **Registers:**  `rax` was `0x0` and is now `0x5ffd50`. `rcx` was `0x3c` and is now `0x5ffd50`. `rdx` was `0x71c18690` and is now `0x5ffd10`. `r8` was `0xe3830d20` and is now `0x5ffcd0`. `r9` was `0xbeeb8da01859f727` and is now `0x7ff6f0326518`. `r11` was `0x94d049bb133111eb` and is now `0x5ac3750595`. `rip` was `0x7ff6f024147d` and is now `0x7ff6f0241482`. The instruction is 5 bytes long (`e8 de 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 47, line 71: `mov ecx, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6f0241482 <main.main_Next+14>:    mov    ecx,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x5ffd50           6290768                r8  0x5ffcd0           6290640              * rip    0x7ff6f0241487     <main.main_Next+19>
  rbx 0x7ff6f032e910     140698568550672        r9  0x7ff6f0326518     140698568516888        eflags 0x206              [ PF IF ]
* rcx 0xff0e0c08         4279110664             r10 0x1                1                      cs     0x33               51
  rdx 0x5ffd10           6290704                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f032e910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number `0xff0e0c08` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd50`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd50` and is now `0xff0e0c08`. `rip` was `0x7ff6f0241482` and is now `0x7ff6f0241487`. The instruction is 5 bytes long (`b9 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 47, line 72: `call ClearBackground`

*fill the window*

```text
(gdb) x/i $rip
=> 0x7ff6f0241487 <main.main_Next+19>:    call   0x7ff6f025abf0 <ClearBackground>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f024148c     <main.main_Next+24>
  rbx 0x7ff6f032e910     140698568550672      * r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x5ffdf0           6290928              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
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
- **Registers:**  `rax` was `0x5ffd50` and is now `0x0`. `rcx` was `0xff0e0c08` and is now `0x5ffdf0`. `rdx` was `0x5ffd10` and is now `0x0`. `r8` was `0x5ffcd0` and is now `0x7ffffffffffffffc`. `r9` was `0x7ff6f0326518` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ac3750595` and is now `0x246`. `rip` was `0x7ff6f0241487` and is now `0x7ff6f024148c`. The instruction is 5 bytes long (`e8 64 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 47, line 73: `call GetFrameTime`

*seconds since the last picture*

> **Your turn: set the clock.** This answer is a time, and your clock is not our clock. Take our number, and all the next steps are the same as in the book. So give the answer yourself: right after `nexti`, type `set $xmm0.v2_int64[0] = 0x3c888889` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff6f024148c <main.main_Next+24>:    call   0x7ff6f024160e <GetFrameTime>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f0241491     <main.main_Next+29>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c888889, 0x0, 0x0, 0x0}, v2_double = {0x3c888889, 0x0}, v16_int8 = {0x89, 0x88, 0x88, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c888889, 0x0, 0x0, 0x0}, v2_int64 = {0x3c888889, 0x0}, uint128 = 0x3c888889}
```

- **What:** It calls a function that we did not write: `GetFrameTime`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.01666667. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6f024148c` and is now `0x7ff6f0241491`. The instruction is 5 bytes long (`e8 7d 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 47, line 74: `mulss xmm0, [Speed]`

*the way in this picture*

```text
(gdb) x/i $rip
=> 0x7ff6f0241491 <main.main_Next+29>:    mulss  xmm0,DWORD PTR [rip+0xa0b71]        # 0x7ff6f02e200a <Speed>
(gdb) x/4xb 0x7ff6f02e200a
0x7ff6f02e200a <Speed>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f0241499     <main.main_Next+37>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/4xb 0x7ff6f02e200a
0x7ff6f02e200a <Speed>:    0x00    0x00    0x48    0x43
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6f02e200a`. That is the place that we call `Speed`. It calculates with the lowest float of each register: 0.01666667 × 200 = 3.333333. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6f0241491` and is now `0x7ff6f0241499`. The instruction is 8 bytes long (`f3 0f 59 05 71 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6f02e200a` (`Speed`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 16 of 47, line 75: `addss xmm0, [Left]`

*add it to the place*

```text
(gdb) x/i $rip
=> 0x7ff6f0241499 <main.main_Next+37>:    addss  xmm0,DWORD PTR [rip+0xa0b65]        # 0x7ff6f02e2006 <Left>
(gdb) x/4xb 0x7ff6f02e2006
0x7ff6f02e2006 <Left>:    0x00    0x00    0xc8    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f02414a1     <main.main_Next+45>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/4xb 0x7ff6f02e2006
0x7ff6f02e2006 <Left>:    0x00    0x00    0xc8    0x42
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x00    0x00
0x7ff6f02e2008 <Left+2>:    0xc8    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x42ce, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x42ce, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42ceaaab, 0x0, 0x0, 0x0}, v2_double = {0x42ceaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xce, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x42ce, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42ceaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x42ceaaab, 0x0}, uint128 = 0x42ceaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6f02e2006`. That is the place that we call `Left`. It calculates with the lowest float of each register: 3.333333 + 100 = 103.3333. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6f0241499` and is now `0x7ff6f02414a1`. The instruction is 8 bytes long (`f3 0f 58 05 65 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6f02e2006` (`Left`): `00 00 c8 42`. The lowest byte stands first. Reading does not change them. As a float that is 100.

#### Step 17 of 47, line 76: `movss [Left], xmm0`

*keep the place*

```text
(gdb) x/i $rip
=> 0x7ff6f02414a1 <main.main_Next+45>:    movss  DWORD PTR [rip+0xa0b5d],xmm0        # 0x7ff6f02e2006 <Left>
(gdb) x/4xb 0x7ff6f02e2006
0x7ff6f02e2006 <Left>:    0x00    0x00    0xc8    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f02414a9     <main.main_Next+53>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/4xb 0x7ff6f02e2006
0x7ff6f02e2006 <Left>:    0xab    0xaa    0xce    0x42
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x42ce, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x42ce, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42ceaaab, 0x0, 0x0, 0x0}, v2_double = {0x42ceaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xce, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x42ce, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42ceaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x42ceaaab, 0x0}, uint128 = 0x42ceaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6f02e2006`. That is the place that we call `Left`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Left]`. The number is 103.3333.
- **Registers:**  `rip` was `0x7ff6f02414a1` and is now `0x7ff6f02414a9`. The instruction is 8 bytes long (`f3 0f 11 05 5d 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6f02e2006` (`Left`) were `00 00 c8 42` and are now `ab aa ce 42`. The lowest byte stands first. As a float that is 103.3333.

#### Step 18 of 47, line 77: `cvttss2si ecx, [Left]`

*column in whole pixels*

```text
(gdb) x/i $rip
=> 0x7ff6f02414a9 <main.main_Next+53>:    cvttss2si ecx,DWORD PTR [rip+0xa0b55]        # 0x7ff6f02e2006 <Left>
(gdb) x/4xb 0x7ff6f02e2006
0x7ff6f02e2006 <Left>:    0xab    0xaa    0xce    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f02414b1     <main.main_Next+61>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x67               103                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/4xb 0x7ff6f02e2006
0x7ff6f02e2006 <Left>:    0xab    0xaa    0xce    0x42
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6f02e2006`. That is the place that we call `Left`. It makes a whole number from the float 103.3333. Everything behind the point is cut off, and `ecx` becomes 103.
- **Registers:**  `rcx` was `0x5ffdf0` and is now `0x67`. `rip` was `0x7ff6f02414a9` and is now `0x7ff6f02414b1`. The instruction is 8 bytes long (`f3 0f 2c 0d 55 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6f02e2006` (`Left`): `ab aa ce 42`. The lowest byte stands first. Reading does not change them. As a float that is 103.3333.

#### Step 19 of 47, line 78: `mov edx, 180`

*row*

```text
(gdb) x/i $rip
=> 0x7ff6f02414b1 <main.main_Next+61>:    mov    edx,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f02414b6     <main.main_Next+66>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x67               103                    r10 0x0                0                      cs     0x33               51
* rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 180 (in hex `0xb4`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xb4`. `rip` was `0x7ff6f02414b1` and is now `0x7ff6f02414b6`. The instruction is 5 bytes long (`ba b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 47, line 79: `mov r8d, 40`

*width*

```text
(gdb) x/i $rip
=> 0x7ff6f02414b6 <main.main_Next+66>:    mov    r8d,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x28               40                   * rip    0x7ff6f02414bc     <main.main_Next+72>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x67               103                    r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 40 (in hex `0x28`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x28`. `rip` was `0x7ff6f02414b6` and is now `0x7ff6f02414bc`. The instruction is 6 bytes long (`41 b8 28 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 47, line 80: `mov r9d, 40`

*height*

```text
(gdb) x/i $rip
=> 0x7ff6f02414bc <main.main_Next+72>:    mov    r9d,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x28               40                   * rip    0x7ff6f02414c2     <main.main_Next+78>
  rbx 0x7ff6f032e910     140698568550672      * r9  0x28               40                     eflags 0x202              [ IF ]
  rcx 0x67               103                    r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 40 (in hex `0x28`) into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x28`. `rip` was `0x7ff6f02414bc` and is now `0x7ff6f02414c2`. The instruction is 6 bytes long (`41 b9 28 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 47, line 81: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6f02414c2 <main.main_Next+78>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0xa0    0xfe    0x5f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x28               40                   * rip    0x7ff6f02414ca     <main.main_Next+86>
  rbx 0x7ff6f032e910     140698568550672        r9  0x28               40                     eflags 0x202              [ IF ]
  rcx 0x67               103                    r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x39    0xff    0x88    0xff
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0x5ffea0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6f02414c2` and is now `0x7ff6f02414ca`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `a0 fe 5f 00` and are now `39 ff 88 ff`. The lowest byte stands first. As a number that is `0xff88ff39` (with a sign that is -7798983).

#### Step 23 of 47, line 82: `call DrawRectangle`

*draw it*

```text
(gdb) x/i $rip
=> 0x7ff6f02414ca <main.main_Next+86>:    call   0x7ff6f0280610 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x955e5b0          156624304            * rip    0x7ff6f02414cf     <main.main_Next+91>
  rbx 0x7ff6f032e910     140698568550672      * r9  0x955e5b0          156624304            * eflags 0x206              [ PF IF ]
* rcx 0x7ff6f03264c8     140698568516808      * r10 0x9610000          157351936              cs     0x33               51
* rdx 0x955e5b0          156624304              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x28, 0x0, 0x0, 0x0}, v2_double = {0x28, 0x0}, v16_int8 = {0x28, 0x0 <repeats 15 times>}, v8_int16 = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x28, 0x0, 0x0, 0x0}, v2_int64 = {0x28, 0x0}, uint128 = 0x28}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eb80000, 0x0, 0x0, 0x0}, v2_double = {0x3eb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3eb80000, 0x0}, uint128 = 0x3eb80000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x67` and is now `0x7ff6f03264c8`. `rdx` was `0xb4` and is now `0x955e5b0`. `r8` was `0x28` and is now `0x955e5b0`. `r9` was `0x28` and is now `0x955e5b0`. `r10` was `0x0` and is now `0x9610000`. `rip` was `0x7ff6f02414ca` and is now `0x7ff6f02414cf`. The instruction is 5 bytes long (`e8 41 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 47, line 83: `call EndDrawing`

*show the picture*

```text
(gdb) x/i $rip
=> 0x7ff6f02414cf <main.main_Next+91>:    call   0x7ff6f0241579 <EndDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6f02414d4     <main.main_Next+96>
  rbx 0x7ff6f032e910     140698568550672      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x70cac0           7391936              * r10 0x7ffd1197a720     140724898604832        cs     0x33               51
* rdx 0x0                0                    * r11 0x3a5800           3823616                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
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

- **What:** It calls a function that we did not write: `EndDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6f03264c8` and is now `0x70cac0`. `rdx` was `0x955e5b0` and is now `0x0`. `r8` was `0x955e5b0` and is now `0x0`. `r9` was `0x955e5b0` and is now `0x0`. `r10` was `0x9610000` and is now `0x7ffd1197a720`. `r11` was `0x246` and is now `0x3a5800`. `rip` was `0x7ff6f02414cf` and is now `0x7ff6f02414d4`. The instruction is 5 bytes long (`e8 a5 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 47, line 84: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6f02414d4 <main.main_Next+96>:    jmp    0x7ff6f0241474 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6f0241474     <main.main_Next>
  rbx 0x7ff6f032e910     140698568550672        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x70cac0           7391936                r10 0x7ffd1197a720     140724898604832        cs     0x33               51
  rdx 0x0                0                      r11 0x3a5800           3823616                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6f02414d4` and is now `0x7ff6f0241474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 47, line 67: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6f0241474 <main.main_Next>:    call   0x7ff6f0241565 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6f0241479     <main.main_Next+5>
  rbx 0x7ff6f032e910     140698568550672        r9  0x0                0                    * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x70cac0           7391936              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x3a5800           3823616                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x7ffd1197a720` and is now `0x2`. `rip` was `0x7ff6f0241474` and is now `0x7ff6f0241479`. The instruction is 5 bytes long (`e8 ec 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 47, line 68: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6f0241479 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6f024147b     <main.main_Next+7>
  rbx 0x7ff6f032e910     140698568550672        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x70cac0           7391936                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x3a5800           3823616                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6f0241479` and is now `0x7ff6f024147b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 47, line 69: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6f024147b <main.main_Next+7>:    jne    0x7ff6f02414d6 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6f024147d     <main.main_Next+9>
  rbx 0x7ff6f032e910     140698568550672        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x70cac0           7391936                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x3a5800           3823616                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6f024147b` and is now `0x7ff6f024147d`. The instruction is 2 bytes long (`75 59`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 47, line 70: `call BeginDrawing`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6f024147d <main.main_Next+9>:    call   0x7ff6f025ac60 <BeginDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x5ffd50           6290768              * r8  0x5ffcd0           6290640              * rip    0x7ff6f0241482     <main.main_Next+14>
  rbx 0x7ff6f032e910     140698568550672      * r9  0x7ff6f0326518     140698568516888      * eflags 0x206              [ PF IF ]
* rcx 0x5ffd50           6290768              * r10 0x1                1                      cs     0x33               51
* rdx 0x5ffd10           6290704              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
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
- **Registers:**  `rax` was `0x0` and is now `0x5ffd50`. `rcx` was `0x70cac0` and is now `0x5ffd50`. `rdx` was `0x0` and is now `0x5ffd10`. `r8` was `0x0` and is now `0x5ffcd0`. `r9` was `0x0` and is now `0x7ff6f0326518`. `r10` was `0x2` and is now `0x1`. `r11` was `0x3a5800` and is now `0x5ac3750595`. `rip` was `0x7ff6f024147d` and is now `0x7ff6f0241482`. The instruction is 5 bytes long (`e8 de 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 47, line 71: `mov ecx, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6f0241482 <main.main_Next+14>:    mov    ecx,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x5ffd50           6290768                r8  0x5ffcd0           6290640              * rip    0x7ff6f0241487     <main.main_Next+19>
  rbx 0x7ff6f032e910     140698568550672        r9  0x7ff6f0326518     140698568516888        eflags 0x206              [ PF IF ]
* rcx 0xff0e0c08         4279110664             r10 0x1                1                      cs     0x33               51
  rdx 0x5ffd10           6290704                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number `0xff0e0c08` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd50`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd50` and is now `0xff0e0c08`. `rip` was `0x7ff6f0241482` and is now `0x7ff6f0241487`. The instruction is 5 bytes long (`b9 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 47, line 72: `call ClearBackground`

*fill the window*

```text
(gdb) x/i $rip
=> 0x7ff6f0241487 <main.main_Next+19>:    call   0x7ff6f025abf0 <ClearBackground>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f024148c     <main.main_Next+24>
  rbx 0x7ff6f032e910     140698568550672      * r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x5ffdf0           6290928              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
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
- **Registers:**  `rax` was `0x5ffd50` and is now `0x0`. `rcx` was `0xff0e0c08` and is now `0x5ffdf0`. `rdx` was `0x5ffd10` and is now `0x0`. `r8` was `0x5ffcd0` and is now `0x7ffffffffffffffc`. `r9` was `0x7ff6f0326518` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ac3750595` and is now `0x246`. `rip` was `0x7ff6f0241487` and is now `0x7ff6f024148c`. The instruction is 5 bytes long (`e8 64 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 47, line 73: `call GetFrameTime`

*seconds since the last picture*

> **Your turn: set the clock.** This answer is a time, and your clock is not our clock. Take our number, and all the next steps are the same as in the book. So give the answer yourself: right after `nexti`, type `set $xmm0.v2_int64[0] = 0x3c888889` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff6f024148c <main.main_Next+24>:    call   0x7ff6f024160e <GetFrameTime>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f0241491     <main.main_Next+29>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c888889, 0x0, 0x0, 0x0}, v2_double = {0x3c888889, 0x0}, v16_int8 = {0x89, 0x88, 0x88, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c888889, 0x0, 0x0, 0x0}, v2_int64 = {0x3c888889, 0x0}, uint128 = 0x3c888889}
```

- **What:** It calls a function that we did not write: `GetFrameTime`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.01666667. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6f024148c` and is now `0x7ff6f0241491`. The instruction is 5 bytes long (`e8 7d 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 47, line 74: `mulss xmm0, [Speed]`

*the way in this picture*

```text
(gdb) x/i $rip
=> 0x7ff6f0241491 <main.main_Next+29>:    mulss  xmm0,DWORD PTR [rip+0xa0b71]        # 0x7ff6f02e200a <Speed>
(gdb) x/4xb 0x7ff6f02e200a
0x7ff6f02e200a <Speed>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f0241499     <main.main_Next+37>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/4xb 0x7ff6f02e200a
0x7ff6f02e200a <Speed>:    0x00    0x00    0x48    0x43
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6f02e200a`. That is the place that we call `Speed`. It calculates with the lowest float of each register: 0.01666667 × 200 = 3.333333. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6f0241491` and is now `0x7ff6f0241499`. The instruction is 8 bytes long (`f3 0f 59 05 71 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6f02e200a` (`Speed`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 34 of 47, line 75: `addss xmm0, [Left]`

*add it to the place*

```text
(gdb) x/i $rip
=> 0x7ff6f0241499 <main.main_Next+37>:    addss  xmm0,DWORD PTR [rip+0xa0b65]        # 0x7ff6f02e2006 <Left>
(gdb) x/4xb 0x7ff6f02e2006
0x7ff6f02e2006 <Left>:    0xab    0xaa    0xce    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f02414a1     <main.main_Next+45>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/4xb 0x7ff6f02e2006
0x7ff6f02e2006 <Left>:    0xab    0xaa    0xce    0x42
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xab    0xaa
0x7ff6f02e2008 <Left+2>:    0xce    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5556, 0x42d5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x42d5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d55556, 0x0, 0x0, 0x0}, v2_double = {0x42d55556, 0x0}, v16_int8 = {0x56, 0x55, 0xd5, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x42d5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d55556, 0x0, 0x0, 0x0}, v2_int64 = {0x42d55556, 0x0}, uint128 = 0x42d55556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6f02e2006`. That is the place that we call `Left`. It calculates with the lowest float of each register: 3.333333 + 103.3333 = 106.6667. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6f0241499` and is now `0x7ff6f02414a1`. The instruction is 8 bytes long (`f3 0f 58 05 65 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6f02e2006` (`Left`): `ab aa ce 42`. The lowest byte stands first. Reading does not change them. As a float that is 103.3333.

#### Step 35 of 47, line 76: `movss [Left], xmm0`

*keep the place*

```text
(gdb) x/i $rip
=> 0x7ff6f02414a1 <main.main_Next+45>:    movss  DWORD PTR [rip+0xa0b5d],xmm0        # 0x7ff6f02e2006 <Left>
(gdb) x/4xb 0x7ff6f02e2006
0x7ff6f02e2006 <Left>:    0xab    0xaa    0xce    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f02414a9     <main.main_Next+53>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/4xb 0x7ff6f02e2006
0x7ff6f02e2006 <Left>:    0x56    0x55    0xd5    0x42
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x7ff6f02e2008 <Left+2>:    0xd5    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5556, 0x42d5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x42d5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d55556, 0x0, 0x0, 0x0}, v2_double = {0x42d55556, 0x0}, v16_int8 = {0x56, 0x55, 0xd5, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x42d5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d55556, 0x0, 0x0, 0x0}, v2_int64 = {0x42d55556, 0x0}, uint128 = 0x42d55556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6f02e2006`. That is the place that we call `Left`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Left]`. The number is 106.6667.
- **Registers:**  `rip` was `0x7ff6f02414a1` and is now `0x7ff6f02414a9`. The instruction is 8 bytes long (`f3 0f 11 05 5d 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6f02e2006` (`Left`) were `ab aa ce 42` and are now `56 55 d5 42`. The lowest byte stands first. As a float that is 106.6667.

#### Step 36 of 47, line 77: `cvttss2si ecx, [Left]`

*column in whole pixels*

```text
(gdb) x/i $rip
=> 0x7ff6f02414a9 <main.main_Next+53>:    cvttss2si ecx,DWORD PTR [rip+0xa0b55]        # 0x7ff6f02e2006 <Left>
(gdb) x/4xb 0x7ff6f02e2006
0x7ff6f02e2006 <Left>:    0x56    0x55    0xd5    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f02414b1     <main.main_Next+61>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x6a               106                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/4xb 0x7ff6f02e2006
0x7ff6f02e2006 <Left>:    0x56    0x55    0xd5    0x42
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x7ff6f02e2008 <Left+2>:    0xd5    0x42    0x00    0x00    0x48    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6f02e2006`. That is the place that we call `Left`. It makes a whole number from the float 106.6667. Everything behind the point is cut off, and `ecx` becomes 106.
- **Registers:**  `rcx` was `0x5ffdf0` and is now `0x6a`. `rip` was `0x7ff6f02414a9` and is now `0x7ff6f02414b1`. The instruction is 8 bytes long (`f3 0f 2c 0d 55 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6f02e2006` (`Left`): `56 55 d5 42`. The lowest byte stands first. Reading does not change them. As a float that is 106.6667.

#### Step 37 of 47, line 78: `mov edx, 180`

*row*

```text
(gdb) x/i $rip
=> 0x7ff6f02414b1 <main.main_Next+61>:    mov    edx,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f02414b6     <main.main_Next+66>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x6a               106                    r10 0x0                0                      cs     0x33               51
* rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x7ff6f02e2008 <Left+2>:    0xd5    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 180 (in hex `0xb4`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xb4`. `rip` was `0x7ff6f02414b1` and is now `0x7ff6f02414b6`. The instruction is 5 bytes long (`ba b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 47, line 79: `mov r8d, 40`

*width*

```text
(gdb) x/i $rip
=> 0x7ff6f02414b6 <main.main_Next+66>:    mov    r8d,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x28               40                   * rip    0x7ff6f02414bc     <main.main_Next+72>
  rbx 0x7ff6f032e910     140698568550672        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x6a               106                    r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x7ff6f02e2008 <Left+2>:    0xd5    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 40 (in hex `0x28`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x28`. `rip` was `0x7ff6f02414b6` and is now `0x7ff6f02414bc`. The instruction is 6 bytes long (`41 b8 28 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 47, line 80: `mov r9d, 40`

*height*

```text
(gdb) x/i $rip
=> 0x7ff6f02414bc <main.main_Next+72>:    mov    r9d,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x28               40                   * rip    0x7ff6f02414c2     <main.main_Next+78>
  rbx 0x7ff6f032e910     140698568550672      * r9  0x28               40                     eflags 0x202              [ IF ]
  rcx 0x6a               106                    r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x7ff6f02e2008 <Left+2>:    0xd5    0x42    0x00    0x00    0x48    0x43
```

- **What:** It puts the number 40 (in hex `0x28`) into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x28`. `rip` was `0x7ff6f02414bc` and is now `0x7ff6f02414c2`. The instruction is 6 bytes long (`41 b9 28 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 47, line 81: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6f02414c2 <main.main_Next+78>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x39    0xff    0x88    0xff
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x28               40                   * rip    0x7ff6f02414ca     <main.main_Next+86>
  rbx 0x7ff6f032e910     140698568550672        r9  0x28               40                     eflags 0x202              [ IF ]
  rcx 0x6a               106                    r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x39    0xff    0x88    0xff
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x7ff6f02e2008 <Left+2>:    0xd5    0x42    0x00    0x00    0x48    0x43
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff6f02414c2` and is now `0x7ff6f02414ca`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe70`: `39 ff 88 ff`. The same bytes stood there before, so nothing looks different.

#### Step 41 of 47, line 82: `call DrawRectangle`

*draw it*

```text
(gdb) x/i $rip
=> 0x7ff6f02414ca <main.main_Next+86>:    call   0x7ff6f0280610 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x955e5b0          156624304            * rip    0x7ff6f02414cf     <main.main_Next+91>
  rbx 0x7ff6f032e910     140698568550672      * r9  0x955e5b0          156624304            * eflags 0x206              [ PF IF ]
* rcx 0x7ff6f03264c8     140698568516808      * r10 0x9610000          157351936              cs     0x33               51
* rdx 0x955e5b0          156624304              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x7ff6f02e2008 <Left+2>:    0xd5    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x28, 0x0, 0x0, 0x0}, v2_double = {0x28, 0x0}, v16_int8 = {0x28, 0x0 <repeats 15 times>}, v8_int16 = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x28, 0x0, 0x0, 0x0}, v2_int64 = {0x28, 0x0}, uint128 = 0x28}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eb80000, 0x0, 0x0, 0x0}, v2_double = {0x3eb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3eb80000, 0x0}, uint128 = 0x3eb80000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x6a` and is now `0x7ff6f03264c8`. `rdx` was `0xb4` and is now `0x955e5b0`. `r8` was `0x28` and is now `0x955e5b0`. `r9` was `0x28` and is now `0x955e5b0`. `r10` was `0x0` and is now `0x9610000`. `rip` was `0x7ff6f02414ca` and is now `0x7ff6f02414cf`. The instruction is 5 bytes long (`e8 41 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 47, line 83: `call EndDrawing`

*show the picture*

```text
(gdb) x/i $rip
=> 0x7ff6f02414cf <main.main_Next+91>:    call   0x7ff6f0241579 <EndDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6f02414d4     <main.main_Next+96>
  rbx 0x7ff6f032e910     140698568550672      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x70cac0           7391936              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x3a5800           3823616                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x7ff6f02e2008 <Left+2>:    0xd5    0x42    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xeafd, 0x6cbb, 0x7a85, 0x3fec, 0xeafd, 0x6cbb, 0x7a85, 0x3fec}, v8_half = {0xeafd, 0x6cbb, 0x7a85, 0x3fec, 0xeafd, 0x6cbb, 0x7a85, 0x3fec}, v4_float = {0x6cbbeafd, 0x3fec7a85, 0x6cbbeafd, 0x3fec7a85}, v2_double = {0x3fec7a856cbbeafd, 0x3fec7a856cbbeafd}, v16_int8 = {0xfd, 0xea, 0xbb, 0x6c, 0x85, 0x7a, 0xec, 0x3f, 0xfd, 0xea, 0xbb, 0x6c, 0x85, 0x7a, 0xec, 0x3f}, v8_int16 = {0xeafd, 0x6cbb, 0x7a85, 0x3fec, 0xeafd, 0x6cbb, 0x7a85, 0x3fec}, v4_int32 = {0x6cbbeafd, 0x3fec7a85, 0x6cbbeafd, 0x3fec7a85}, v2_int64 = {0x3fec7a856cbbeafd, 0x3fec7a856cbbeafd}, uint128 = 0x3fec7a856cbbeafd3fec7a856cbbeafd}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x6eb0, 0x93de, 0x3ee2, 0x3fad, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6eb0, 0x93de, 0x3ee2, 0x3fad, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x93de6eb0, 0x3fad3ee2, 0x0, 0x0}, v2_double = {0x3fad3ee293de6eb0, 0x0}, v16_int8 = {0xb0, 0x6e, 0xde, 0x93, 0xe2, 0x3e, 0xad, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6eb0, 0x93de, 0x3ee2, 0x3fad, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x93de6eb0, 0x3fad3ee2, 0x0, 0x0}, v2_int64 = {0x3fad3ee293de6eb0, 0x0}, uint128 = 0x3fad3ee293de6eb0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `EndDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6f03264c8` and is now `0x70cac0`. `rdx` was `0x955e5b0` and is now `0x0`. `r8` was `0x955e5b0` and is now `0x0`. `r9` was `0x955e5b0` and is now `0x0`. `r10` was `0x9610000` and is now `0x1`. `r11` was `0x246` and is now `0x3a5800`. `rip` was `0x7ff6f02414cf` and is now `0x7ff6f02414d4`. The instruction is 5 bytes long (`e8 a5 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 47, line 84: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6f02414d4 <main.main_Next+96>:    jmp    0x7ff6f0241474 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6f0241474     <main.main_Next>
  rbx 0x7ff6f032e910     140698568550672        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x70cac0           7391936                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3a5800           3823616                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0x56    0x55
0x7ff6f02e2008 <Left+2>:    0xd5    0x42    0x00    0x00    0x48    0x43
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6f02414d4` and is now `0x7ff6f0241474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. Type:

```powershell
(gdb) tbreak *main+43
(gdb) continue
(gdb) set $eflags &= ~0x40
(gdb) tbreak *main+134
(gdb) continue
```

#### Step 44 of 47, line 86: `call CloseWindow`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff6f02414d6 <main.main_Close>:    call   0x7ff6f0262c10 <CloseWindow>
(gdb) nexti
[Thread 15048.0x4fe8 exited with code 0]
[Thread 15048.0x4960 exited with code 1]
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f02414db     <main.main_Pop_Regi…
  rbx 0x7ff6f032e910     140698568550672        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff6f02ef6e3     140698568292067        cs     0x33               51
* rdx 0x7ff6f02ef6e3     140698568292067      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xff    0xff
0x7ff6f02e2008 <Left+2>:    0x95    0x43    0x00    0x00    0x48    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `CloseWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x70cac0` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff6f02ef6e3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x3d` and is now `0x7ff6f02ef6e3`. `r11` was `0x3a5800` and is now `0x246`. `rip` was `0x7ff6f02414d6` and is now `0x7ff6f02414db`. The instruction is 5 bytes long (`e8 35 17 02 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 47, line 88: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6f02414db <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f02414dd     <main.main_Pop_Regi…
  rbx 0x7ff6f032e910     140698568550672        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff6f02ef6e3     140698568292067        cs     0x33               51
  rdx 0x7ff6f02ef6e3     140698568292067        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6f032e910
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000ff88ff39    0x00007ff6f032e910
0x5ffe80:    0x0000000000000001    0x00007ff6f02410c9
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xff    0xff
0x7ff6f02e2008 <Left+2>:    0x95    0x43    0x00    0x00    0x48    0x43
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6f02414db` and is now `0x7ff6f02414dd`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 47, line 89: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f02414dd <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f02414e1     <main.main_Pop_Regi…
  rbx 0x7ff6f032e910     140698568550672        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6f02ef6e3     140698568292067        cs     0x33               51
  rdx 0x7ff6f02ef6e3     140698568292067        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6f02410c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6f02df580    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xff    0xff
0x7ff6f02e2008 <Left+2>:    0x95    0x43    0x00    0x00    0x48    0x43
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff6f02414dd` and is now `0x7ff6f02414e1`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 47 of 47, line 90: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6f02414e1 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f02410c9     <__tmainCRTStartup+…
  rbx 0x7ff6f032e910     140698568550672        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6f02ef6e3     140698568292067        cs     0x33               51
  rdx 0x7ff6f02ef6e3     140698568292067        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6d8c00           7179264                es     0x2b               43
  rbp 0x7ff6f032e918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6d8790           7178128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6f02df580
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/14xb 0x7ff6f02e2000
0x7ff6f02e2000 <__data_start__>:    0x4f    0x72    0x64    0x65    0x72    0x00    0xff    0xff
0x7ff6f02e2008 <Left+2>:    0x95    0x43    0x00    0x00    0x48    0x43
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6f02410c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6f02414e1` and is now `0x7ff6f02410c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 24 f0 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `ball.asm`: the source code

```nasm
;
; FILE: ball.asm
;
; DESCRIPTION:
; A ball flies through the window and bounces.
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
extern GetFrameTime                                             ; gives the time of one picture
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
  db        "Ball", 0                                           ; title of the window
Left:
  dd        40.0                                                ; column of the ball
Speed:
  dd        300.0                                               ; pixels per second
Edge:
  dd        600.0                                               ; last column that is allowed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a ball with the same speed on every computer.
;
; @details The way is the speed times the time.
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
  call      GetFrameTime                                        ; seconds since the last picture
  mulss     xmm0, [Speed]                                       ; the way in this picture
  addss     xmm0, [Left]                                        ; add it to the place
  xorps     xmm1, xmm1                                          ; the left edge is 0
  ucomiss   xmm0, xmm1                                          ; is the ball too far left?
  jb        .main_Bounce                                        ; yes, turn around
  ucomiss   xmm0, [Edge]                                        ; is it too far right?
  jbe       .main_Keep                                          ; no, all is well
.main_Bounce:
  maxss     xmm0, xmm1                                          ; not farther than the left edge
  minss     xmm0, [Edge]                                        ; not farther than the right edge
  subss     xmm1, [Speed]                                       ; 0 minus the speed
  movss     [Speed], xmm1                                       ; turns it around
.main_Keep:
  movss     [Left], xmm0                                        ; keep the place
  cvttss2si ecx, [Left]                                         ; column in whole pixels
  mov       edx, 180                                            ; row
  mov       r8d, 40                                             ; width
  mov       r9d, 40                                             ; height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw the ball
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
| 19       | `extern GetFrameTime`       | `GetFrameTime` is not in this file. The linker finds it in a library. |
| 20       | `extern InitWindow`         | `InitWindow` is not in this file. The linker finds it in a library. |
| 21       | `extern SetTargetFPS`       | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 22       | `extern WindowShouldClose`  | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 24       | `global main`               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 26       | `WIDTH equ 640`             | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `HEIGHT equ 400`            | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `NIGHT equ 0xFF0E0C08`      | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `GREEN equ 0xFF88FF39`      | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 35       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 36       | `Title:`                    | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 37       | `db "Ball", 0`              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `Left:`                     | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 39       | `dd 40.0`                   | It writes a number into memory. `dd` means 4 bytes for each number. |
| 40       | `Speed:`                    | A name for the memory that follows. In the code, `Speed` is the address of its first byte, and `[Speed]` is what lies there. |
| 41       | `dd 300.0`                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 42       | `Edge:`                     | A name for the memory that follows. In the code, `Edge` is the address of its first byte, and `[Edge]` is what lies there. |
| 43       | `dd 600.0`                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 49       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `main:`                     | The function `main` begins here. What it does: Moves a ball with the same speed on every computer. |
| 60       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 61       | `sub rsp, 56`               | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 62       | `mov ecx, WIDTH`            | It puts the number `WIDTH` (that is 640) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 63       | `mov edx, HEIGHT`           | It puts the number `HEIGHT` (that is 400) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 64       | `lea r8, [Title]`           | It works out the address of `Title` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `call InitWindow`           | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. |
| 66       | `mov ecx, 60`               | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 67       | `call SetTargetFPS`         | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. |
| 68       | `.main_Next:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 69       | `call WindowShouldClose`    | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. |
| 70       | `test al, al`               | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 71       | `jnz .main_Close`           | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 72       | `call BeginDrawing`         | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. |
| 73       | `mov ecx, NIGHT`            | It puts the number `NIGHT` (that is 0xFF0E0C08) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 74       | `call ClearBackground`      | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. |
| 75       | `call GetFrameTime`         | It calls the function `GetFrameTime`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `GetFrameTime`. When `GetFrameTime` is done, its `ret` comes back to the next line. What `GetFrameTime` does: gives the time of one picture. |
| 76       | `mulss xmm0, [Speed]`       | It multiplies `xmm0` by the number in memory at the place that is called `Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 77       | `addss xmm0, [Left]`        | It adds the number in memory at the place that is called `Left` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 78       | `xorps xmm1, xmm1`          | It compares `xmm1` with itself, bit by bit. Equal bits give 0, so all of `xmm1` becomes 0. That is 0.0 as a float. No flag changes. |
| 79       | `ucomiss xmm0, xmm1`        | It compares the float in `xmm0` with the number in `xmm1`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 80       | `jb .main_Bounce`           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Bounce`. If no, it simply goes on with the next line. |
| 81       | `ucomiss xmm0, [Edge]`      | It compares the float in `xmm0` with the number in memory at the place that is called `Edge`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 82       | `jbe .main_Keep`            | It asks: was the first number below or equal, without a sign? The flags know it: yes means CF is 1 or ZF is 1. If yes, the program goes on at `.main_Keep`. If no, it simply goes on with the next line. |
| 83       | `.main_Bounce:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Bounce`. |
| 84       | `maxss xmm0, xmm1`          | It compares the float in `xmm0` with the number in `xmm1`, and keeps the larger one in `xmm0`. There is no jump. No flag changes. |
| 85       | `minss xmm0, [Edge]`        | It compares the float in `xmm0` with the number in memory at the place that is called `Edge`, and keeps the smaller one in `xmm0`. There is no jump. No flag changes. |
| 86       | `subss xmm1, [Speed]`       | It subtracts the number in memory at the place that is called `Speed` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 87       | `movss [Speed], xmm1`       | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Speed`. No flag changes. |
| 88       | `.main_Keep:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Keep`. |
| 89       | `movss [Left], xmm0`        | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Left`. No flag changes. |
| 90       | `cvttss2si ecx, [Left]`     | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the place that is called `Left` and puts the result into `ecx`. No flag changes. |
| 91       | `mov edx, 180`              | It puts the number 180 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 92       | `mov r8d, 40`               | It puts the number 40 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 93       | `mov r9d, 40`               | It puts the number 40 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 94       | `mov dword [rsp+32], GREEN` | It copies the number `GREEN` (that is 0xFF88FF39) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 95       | `call DrawRectangle`        | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 96       | `call EndDrawing`           | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. |
| 97       | `jmp .main_Next`            | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 98       | `.main_Close:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 99       | `call CloseWindow`          | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. |
| 100      | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 101      | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 102      | `add rsp, 56`               | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 103      | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `ball` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK068
PS> nasm -f win64 ball.asm
PS> gcc ball.obj -o ball.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> gdb -q .\ball.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff74ecf1450 in main ()
(gdb) x/i $rip
=> 0x7ff74ecf1450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 68 ball
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 61, line 61: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff74eddea50     140700156815952        r8  0x6df840           7206976              * rip    0x7ff74ecf1454     <main+4>
  rbx 0x7ff74edde910     140700156815632        r9  0x6d9d88           7183752                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xa435b94d5b10     180550649076496        cs     0x33               51
  rdx 0x6d8c30           7179312                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff74edde910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff74ecf1450` and is now `0x7ff74ecf1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 61, line 62: `mov ecx, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1454 <main+4>:    mov    ecx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ff74eddea50     140700156815952        r8  0x6df840           7206976              * rip    0x7ff74ecf1459     <main+9>
  rbx 0x7ff74edde910     140700156815632        r9  0x6d9d88           7183752                eflags 0x206              [ PF IF ]
* rcx 0x280              640                    r10 0xa435b94d5b10     180550649076496        cs     0x33               51
  rdx 0x6d8c30           7179312                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff74edde910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It puts the number 640 (in hex `0x280`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x280`. `rip` was `0x7ff74ecf1454` and is now `0x7ff74ecf1459`. The instruction is 5 bytes long (`b9 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 61, line 63: `mov edx, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1459 <main+9>:    mov    edx,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ff74eddea50     140700156815952        r8  0x6df840           7206976              * rip    0x7ff74ecf145e     <main+14>
  rbx 0x7ff74edde910     140700156815632        r9  0x6d9d88           7183752                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0xa435b94d5b10     180550649076496        cs     0x33               51
* rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff74edde910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It puts the number 400 (in hex `0x190`) into `edx`. That fills 4 bytes. Before, `edx` held `0x6d8c30`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6d8c30` and is now `0x190`. `rip` was `0x7ff74ecf1459` and is now `0x7ff74ecf145e`. The instruction is 5 bytes long (`ba 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 61, line 64: `lea r8, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff74ecf145e <main+14>:    lea    r8,[rip+0xa0b9b]        # 0x7ff74ed92000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff74eddea50     140700156815952      * r8  0x7ff74ed92000     140700156502016      * rip    0x7ff74ecf1465     <main+21>
  rbx 0x7ff74edde910     140700156815632        r9  0x6d9d88           7183752                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0xa435b94d5b10     180550649076496        cs     0x33               51
  rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff74edde910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff74ed92000` goes into `r8`. This is the address of `Title`.
- **Registers:**  `r8` was `0x6df840` and is now `0x7ff74ed92000`. `rip` was `0x7ff74ecf145e` and is now `0x7ff74ecf1465`. The instruction is 7 bytes long (`4c 8d 05 9b 0b 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 61, line 65: `call InitWindow`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1465 <main+21>:    call   0x7ff74ecf1520 <InitWindow>
(gdb) nexti
[New Thread 24172.0x30a8]
[New Thread 24172.0x339c]
[New Thread 24172.0x410]
[New Thread 24172.0x28e4]
[Thread 24172.0x28e4 exited with code 0]
[New Thread 24172.0x6614]
[New Thread 24172.0x62a0]
[New Thread 24172.0x3494]
[New Thread 24172.0x3224]
[Thread 24172.0x3224 exited with code 0]
[Thread 24172.0x6614 exited with code 1]
[New Thread 24172.0x5a10]
[New Thread 24172.0x2130]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff74ecf146a     <main+26>
  rbx 0x7ff74edde910     140700156815632      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x78dde6e5fd29f055 8709371129873690709  * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff74edde910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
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
- **Registers:**  `rax` was `0x7ff74eddea50` and is now `0xf893a2eefb32555e`. `rcx` was `0x280` and is now `0x78dde6e5fd29f055`. `rdx` was `0x190` and is now `0x71c18690`. `r8` was `0x7ff74ed92000` and is now `0xe3830d20`. `r9` was `0x6d9d88` and is now `0xbeeb8da01859f727`. `r10` was `0xa435b94d5b10` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff74ecf1465` and is now `0x7ff74ecf146a`. The instruction is 5 bytes long (`e8 b6 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 61, line 66: `mov ecx, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x7ff74ecf146a <main+26>:    mov    ecx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff74ecf146f     <main+31>
  rbx 0x7ff74edde910     140700156815632        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff74edde910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It puts the number 60 (in hex `0x3c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xfd29f055`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x7ff74ecf146a` and is now `0x7ff74ecf146f`. The instruction is 5 bytes long (`b9 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 61, line 67: `call SetTargetFPS`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x7ff74ecf146f <main+31>:    call   0x7ff74ecf1658 <SetTargetFPS>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff74ecf1474     <main.main_Next>
  rbx 0x7ff74edde910     140700156815632        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff74edde910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It calls a function that we did not write: `SetTargetFPS`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff74ecf146f` and is now `0x7ff74ecf1474`. The instruction is 5 bytes long (`e8 e4 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 61, line 69: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1474 <main.main_Next>:    call   0x7ff74ecf1595 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff74ecf1479     <main.main_Next+5>
  rbx 0x7ff74edde910     140700156815632        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x3c               60                   * r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff74edde910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x1`. `rip` was `0x7ff74ecf1474` and is now `0x7ff74ecf1479`. The instruction is 5 bytes long (`e8 1c 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 61, line 70: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1479 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff74ecf147b     <main.main_Next+7>
  rbx 0x7ff74edde910     140700156815632        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff74edde910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff74ecf1479` and is now `0x7ff74ecf147b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 61, line 71: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff74ecf147b <main.main_Next+7>:    jne    0x7ff74ecf150a <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff74ecf1481     <main.main_Next+13>
  rbx 0x7ff74edde910     140700156815632        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff74edde910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff74ecf147b` and is now `0x7ff74ecf1481`. The instruction is 6 bytes long (`0f 85 89 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 61, line 72: `call BeginDrawing`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1481 <main.main_Next+13>:    call   0x7ff74ed0aca0 <BeginDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x5ffd50           6290768              * r8  0x5ffcd0           6290640              * rip    0x7ff74ecf1486     <main.main_Next+18>
  rbx 0x7ff74edde910     140700156815632      * r9  0x7ff74edd6518     140700156781848      * eflags 0x206              [ PF IF ]
* rcx 0x5ffd50           6290768                r10 0x1                1                      cs     0x33               51
* rdx 0x5ffd10           6290704              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff74edde910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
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
- **Registers:**  `rax` was `0x0` and is now `0x5ffd50`. `rcx` was `0x3c` and is now `0x5ffd50`. `rdx` was `0x71c18690` and is now `0x5ffd10`. `r8` was `0xe3830d20` and is now `0x5ffcd0`. `r9` was `0xbeeb8da01859f727` and is now `0x7ff74edd6518`. `r11` was `0x94d049bb133111eb` and is now `0x5ac3750595`. `rip` was `0x7ff74ecf1481` and is now `0x7ff74ecf1486`. The instruction is 5 bytes long (`e8 1a 98 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 61, line 73: `mov ecx, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1486 <main.main_Next+18>:    mov    ecx,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x5ffd50           6290768                r8  0x5ffcd0           6290640              * rip    0x7ff74ecf148b     <main.main_Next+23>
  rbx 0x7ff74edde910     140700156815632        r9  0x7ff74edd6518     140700156781848        eflags 0x206              [ PF IF ]
* rcx 0xff0e0c08         4279110664             r10 0x1                1                      cs     0x33               51
  rdx 0x5ffd10           6290704                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff74edde910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It puts the number `0xff0e0c08` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd50`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd50` and is now `0xff0e0c08`. `rip` was `0x7ff74ecf1486` and is now `0x7ff74ecf148b`. The instruction is 5 bytes long (`b9 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 61, line 74: `call ClearBackground`

*fill the window*

```text
(gdb) x/i $rip
=> 0x7ff74ecf148b <main.main_Next+23>:    call   0x7ff74ed0ac30 <ClearBackground>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf1490     <main.main_Next+28>
  rbx 0x7ff74edde910     140700156815632      * r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x5ffdf0           6290928              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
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
- **Registers:**  `rax` was `0x5ffd50` and is now `0x0`. `rcx` was `0xff0e0c08` and is now `0x5ffdf0`. `rdx` was `0x5ffd10` and is now `0x0`. `r8` was `0x5ffcd0` and is now `0x7ffffffffffffffc`. `r9` was `0x7ff74edd6518` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ac3750595` and is now `0x246`. `rip` was `0x7ff74ecf148b` and is now `0x7ff74ecf1490`. The instruction is 5 bytes long (`e8 a0 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 61, line 75: `call GetFrameTime`

*seconds since the last picture*

> **Your turn: set the clock.** This answer is a time, and your clock is not our clock. Take our number, and all the next steps are the same as in the book. So give the answer yourself: right after `nexti`, type `set $xmm0.v2_int64[0] = 0x3c888889` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff74ecf1490 <main.main_Next+28>:    call   0x7ff74ecf163e <GetFrameTime>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf1495     <main.main_Next+33>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c888889, 0x0, 0x0, 0x0}, v2_double = {0x3c888889, 0x0}, v16_int8 = {0x89, 0x88, 0x88, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c888889, 0x0, 0x0, 0x0}, v2_int64 = {0x3c888889, 0x0}, uint128 = 0x3c888889}
```

- **What:** It calls a function that we did not write: `GetFrameTime`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.01666667. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff74ecf1490` and is now `0x7ff74ecf1495`. The instruction is 5 bytes long (`e8 a9 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 61, line 76: `mulss xmm0, [Speed]`

*the way in this picture*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1495 <main.main_Next+33>:    mulss  xmm0,DWORD PTR [rip+0xa0b6c]        # 0x7ff74ed92009 <Speed>
(gdb) x/4xb 0x7ff74ed92009
0x7ff74ed92009 <Speed>:    0x00    0x00    0x96    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf149d     <main.main_Next+41>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed92009
0x7ff74ed92009 <Speed>:    0x00    0x00    0x96    0x43
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00001, 0x0, 0x0, 0x0}, v2_double = {0x40a00001, 0x0}, v16_int8 = {0x1, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00001, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00001, 0x0}, uint128 = 0x40a00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed92009`. That is the place that we call `Speed`. It calculates with the lowest float of each register: 0.01666667 × 300 = 5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff74ecf1495` and is now `0x7ff74ecf149d`. The instruction is 8 bytes long (`f3 0f 59 05 6c 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74ed92009` (`Speed`): `00 00 96 43`. The lowest byte stands first. Reading does not change them. As a float that is 300.

#### Step 16 of 61, line 77: `addss xmm0, [Left]`

*add it to the place*

```text
(gdb) x/i $rip
=> 0x7ff74ecf149d <main.main_Next+41>:    addss  xmm0,DWORD PTR [rip+0xa0b60]        # 0x7ff74ed92005 <Left>
(gdb) x/4xb 0x7ff74ed92005
0x7ff74ed92005 <Left>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14a5     <main.main_Next+49>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed92005
0x7ff74ed92005 <Left>:    0x00    0x00    0x20    0x42
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed92005`. That is the place that we call `Left`. It calculates with the lowest float of each register: 5 + 40 = 45. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff74ecf149d` and is now `0x7ff74ecf14a5`. The instruction is 8 bytes long (`f3 0f 58 05 60 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74ed92005` (`Left`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 17 of 61, line 78: `xorps xmm1, xmm1`

*the left edge is 0*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14a5 <main.main_Next+49>:    xorps  xmm1,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14a8     <main.main_Next+52>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm1` are 0 now.
- **Registers:**  `rip` was `0x7ff74ecf14a5` and is now `0x7ff74ecf14a8`. The instruction is 3 bytes long (`0f 57 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 61, line 79: `ucomiss xmm0, xmm1`

*is the ball too far left?*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14a8 <main.main_Next+52>:    ucomiss xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14ab     <main.main_Next+55>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares two floats: 45 and 0. The first one is larger. The answer is only in the flags: `ZF` = 0, `CF` = 0, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x7ff74ecf14a8` and is now `0x7ff74ecf14ab`. The instruction is 3 bytes long (`0f 2e c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. They had the same numbers before, so nothing looks different. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 61, line 80: `jb .main_Bounce`

*yes, turn around*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14ab <main.main_Next+55>:    jb     0x7ff74ecf14b6 <main.main_Bounce>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14ad     <main.main_Next+57>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff74ecf14ab` and is now `0x7ff74ecf14ad`. The instruction is 2 bytes long (`72 09`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 61, line 81: `ucomiss xmm0, [Edge]`

*is it too far right?*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14ad <main.main_Next+57>:    ucomiss xmm0,DWORD PTR [rip+0xa0b59]        # 0x7ff74ed9200d <Edge>
(gdb) x/4xb 0x7ff74ed9200d
0x7ff74ed9200d <Edge>:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14b4     <main.main_Next+64>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                * eflags 0x203              [ CF IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed9200d
0x7ff74ed9200d <Edge>:    0x00    0x00    0x16    0x44
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed9200d`. That is the place that we call `Edge`. It compares two floats: 45 and 600. The first one is smaller. The answer is only in the flags: `ZF` = 0, `CF` = 1, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x7ff74ecf14ad` and is now `0x7ff74ecf14b4`. The instruction is 7 bytes long (`0f 2e 05 59 0b 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `CF` was 0 and is now 1. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74ed9200d` (`Edge`): `00 00 16 44`. The lowest byte stands first. Reading does not change them. As a float that is 600.

#### Step 21 of 61, line 82: `jbe .main_Keep`

*no, all is well*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14b4 <main.main_Next+64>:    jbe    0x7ff74ecf14d2 <main.main_Keep>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14d2     <main.main_Keep>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x203              [ CF IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x20
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It asks the flags: is it true that the first number was below or equal, without a sign? That is so when CF is 1 or ZF is 1. Right now `CF` = 1, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Keep`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff74ecf14b4` and is now `0x7ff74ecf14d2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 61, line 89: `movss [Left], xmm0`

*keep the place*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14d2 <main.main_Keep>:    movss  DWORD PTR [rip+0xa0b2b],xmm0        # 0x7ff74ed92005 <Left>
(gdb) x/4xb 0x7ff74ed92005
0x7ff74ed92005 <Left>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14da     <main.main_Keep+8>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x203              [ CF IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed92005
0x7ff74ed92005 <Left>:    0x00    0x00    0x34    0x42
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed92005`. That is the place that we call `Left`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Left]`. The number is 45.
- **Registers:**  `rip` was `0x7ff74ecf14d2` and is now `0x7ff74ecf14da`. The instruction is 8 bytes long (`f3 0f 11 05 2b 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff74ed92005` (`Left`) were `00 00 20 42` and are now `00 00 34 42`. The lowest byte stands first. As a float that is 45.

#### Step 23 of 61, line 90: `cvttss2si ecx, [Left]`

*column in whole pixels*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14da <main.main_Keep+8>:    cvttss2si ecx,DWORD PTR [rip+0xa0b23]        # 0x7ff74ed92005 <Left>
(gdb) x/4xb 0x7ff74ed92005
0x7ff74ed92005 <Left>:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14e2     <main.main_Keep+16>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x203              [ CF IF ]
* rcx 0x2d               45                     r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed92005
0x7ff74ed92005 <Left>:    0x00    0x00    0x34    0x42
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed92005`. That is the place that we call `Left`. It makes a whole number from the float 45. Everything behind the point is cut off, and `ecx` becomes 45.
- **Registers:**  `rcx` was `0x5ffdf0` and is now `0x2d`. `rip` was `0x7ff74ecf14da` and is now `0x7ff74ecf14e2`. The instruction is 8 bytes long (`f3 0f 2c 0d 23 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74ed92005` (`Left`): `00 00 34 42`. The lowest byte stands first. Reading does not change them. As a float that is 45.

#### Step 24 of 61, line 91: `mov edx, 180`

*row*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14e2 <main.main_Keep+16>:    mov    edx,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14e7     <main.main_Keep+21>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x203              [ CF IF ]
  rcx 0x2d               45                     r10 0x0                0                      cs     0x33               51
* rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It puts the number 180 (in hex `0xb4`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xb4`. `rip` was `0x7ff74ecf14e2` and is now `0x7ff74ecf14e7`. The instruction is 5 bytes long (`ba b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 61, line 92: `mov r8d, 40`

*width*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14e7 <main.main_Keep+21>:    mov    r8d,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x28               40                   * rip    0x7ff74ecf14ed     <main.main_Keep+27>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x203              [ CF IF ]
  rcx 0x2d               45                     r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It puts the number 40 (in hex `0x28`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x28`. `rip` was `0x7ff74ecf14e7` and is now `0x7ff74ecf14ed`. The instruction is 6 bytes long (`41 b8 28 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 61, line 93: `mov r9d, 40`

*height*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14ed <main.main_Keep+27>:    mov    r9d,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x28               40                   * rip    0x7ff74ecf14f3     <main.main_Keep+33>
  rbx 0x7ff74edde910     140700156815632      * r9  0x28               40                     eflags 0x203              [ CF IF ]
  rcx 0x2d               45                     r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It puts the number 40 (in hex `0x28`) into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x28`. `rip` was `0x7ff74ecf14ed` and is now `0x7ff74ecf14f3`. The instruction is 6 bytes long (`41 b9 28 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 61, line 94: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14f3 <main.main_Keep+33>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0xa0    0xfe    0x5f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x28               40                   * rip    0x7ff74ecf14fb     <main.main_Keep+41>
  rbx 0x7ff74edde910     140700156815632        r9  0x28               40                     eflags 0x203              [ CF IF ]
  rcx 0x2d               45                     r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x39    0xff    0x88    0xff
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0x5ffea0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff74ecf14f3` and is now `0x7ff74ecf14fb`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `a0 fe 5f 00` and are now `39 ff 88 ff`. The lowest byte stands first. As a number that is `0xff88ff39` (with a sign that is -7798983).

#### Step 28 of 61, line 95: `call DrawRectangle`

*draw the ball*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14fb <main.main_Keep+41>:    call   0x7ff74ed30650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x95bd8f0          157014256            * rip    0x7ff74ecf1500     <main.main_Keep+46>
  rbx 0x7ff74edde910     140700156815632      * r9  0x95bd8f0          157014256            * eflags 0x206              [ PF IF ]
* rcx 0x7ff74edd64c8     140700156781768      * r10 0x9661070          157683824              cs     0x33               51
* rdx 0x95bd8f0          157014256              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x28, 0x0, 0x0, 0x0}, v2_double = {0x28, 0x0}, v16_int8 = {0x28, 0x0 <repeats 15 times>}, v8_int16 = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x28, 0x0, 0x0, 0x0}, v2_int64 = {0x28, 0x0}, uint128 = 0x28}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eb80000, 0x0, 0x0, 0x0}, v2_double = {0x3eb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3eb80000, 0x0}, uint128 = 0x3eb80000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2d` and is now `0x7ff74edd64c8`. `rdx` was `0xb4` and is now `0x95bd8f0`. `r8` was `0x28` and is now `0x95bd8f0`. `r9` was `0x28` and is now `0x95bd8f0`. `r10` was `0x0` and is now `0x9661070`. `rip` was `0x7ff74ecf14fb` and is now `0x7ff74ecf1500`. The instruction is 5 bytes long (`e8 50 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 61, line 96: `call EndDrawing`

*show the picture*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1500 <main.main_Keep+46>:    call   0x7ff74ecf15a9 <EndDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff74ecf1505     <main.main_Keep+51>
  rbx 0x7ff74edde910     140700156815632      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x70ee50           7401040              * r10 0x7ffd1197a720     140724898604832        cs     0x33               51
* rdx 0x0                0                    * r11 0x2be800           2877440                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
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

- **What:** It calls a function that we did not write: `EndDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff74edd64c8` and is now `0x70ee50`. `rdx` was `0x95bd8f0` and is now `0x0`. `r8` was `0x95bd8f0` and is now `0x0`. `r9` was `0x95bd8f0` and is now `0x0`. `r10` was `0x9661070` and is now `0x7ffd1197a720`. `r11` was `0x246` and is now `0x2be800`. `rip` was `0x7ff74ecf1500` and is now `0x7ff74ecf1505`. The instruction is 5 bytes long (`e8 a4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 61, line 97: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1505 <main.main_Keep+51>:    jmp    0x7ff74ecf1474 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff74ecf1474     <main.main_Next>
  rbx 0x7ff74edde910     140700156815632        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x70ee50           7401040                r10 0x7ffd1197a720     140724898604832        cs     0x33               51
  rdx 0x0                0                      r11 0x2be800           2877440                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff74ecf1505` and is now `0x7ff74ecf1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 61, line 69: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1474 <main.main_Next>:    call   0x7ff74ecf1595 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff74ecf1479     <main.main_Next+5>
  rbx 0x7ff74edde910     140700156815632        r9  0x0                0                    * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x70ee50           7401040              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2be800           2877440                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x7ffd1197a720` and is now `0x2`. `rip` was `0x7ff74ecf1474` and is now `0x7ff74ecf1479`. The instruction is 5 bytes long (`e8 1c 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 61, line 70: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1479 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff74ecf147b     <main.main_Next+7>
  rbx 0x7ff74edde910     140700156815632        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x70ee50           7401040                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2be800           2877440                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff74ecf1479` and is now `0x7ff74ecf147b`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 61, line 71: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff74ecf147b <main.main_Next+7>:    jne    0x7ff74ecf150a <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff74ecf1481     <main.main_Next+13>
  rbx 0x7ff74edde910     140700156815632        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x70ee50           7401040                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2be800           2877440                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff74ecf147b` and is now `0x7ff74ecf1481`. The instruction is 6 bytes long (`0f 85 89 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 61, line 72: `call BeginDrawing`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1481 <main.main_Next+13>:    call   0x7ff74ed0aca0 <BeginDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x5ffd50           6290768              * r8  0x5ffcd0           6290640              * rip    0x7ff74ecf1486     <main.main_Next+18>
  rbx 0x7ff74edde910     140700156815632      * r9  0x7ff74edd6518     140700156781848      * eflags 0x206              [ PF IF ]
* rcx 0x5ffd50           6290768              * r10 0x1                1                      cs     0x33               51
* rdx 0x5ffd10           6290704              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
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
- **Registers:**  `rax` was `0x0` and is now `0x5ffd50`. `rcx` was `0x70ee50` and is now `0x5ffd50`. `rdx` was `0x0` and is now `0x5ffd10`. `r8` was `0x0` and is now `0x5ffcd0`. `r9` was `0x0` and is now `0x7ff74edd6518`. `r10` was `0x2` and is now `0x1`. `r11` was `0x2be800` and is now `0x5ac3750595`. `rip` was `0x7ff74ecf1481` and is now `0x7ff74ecf1486`. The instruction is 5 bytes long (`e8 1a 98 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 61, line 73: `mov ecx, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1486 <main.main_Next+18>:    mov    ecx,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x5ffd50           6290768                r8  0x5ffcd0           6290640              * rip    0x7ff74ecf148b     <main.main_Next+23>
  rbx 0x7ff74edde910     140700156815632        r9  0x7ff74edd6518     140700156781848        eflags 0x206              [ PF IF ]
* rcx 0xff0e0c08         4279110664             r10 0x1                1                      cs     0x33               51
  rdx 0x5ffd10           6290704                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It puts the number `0xff0e0c08` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd50`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd50` and is now `0xff0e0c08`. `rip` was `0x7ff74ecf1486` and is now `0x7ff74ecf148b`. The instruction is 5 bytes long (`b9 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 61, line 74: `call ClearBackground`

*fill the window*

```text
(gdb) x/i $rip
=> 0x7ff74ecf148b <main.main_Next+23>:    call   0x7ff74ed0ac30 <ClearBackground>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf1490     <main.main_Next+28>
  rbx 0x7ff74edde910     140700156815632      * r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x5ffdf0           6290928              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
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
- **Registers:**  `rax` was `0x5ffd50` and is now `0x0`. `rcx` was `0xff0e0c08` and is now `0x5ffdf0`. `rdx` was `0x5ffd10` and is now `0x0`. `r8` was `0x5ffcd0` and is now `0x7ffffffffffffffc`. `r9` was `0x7ff74edd6518` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ac3750595` and is now `0x246`. `rip` was `0x7ff74ecf148b` and is now `0x7ff74ecf1490`. The instruction is 5 bytes long (`e8 a0 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 61, line 75: `call GetFrameTime`

*seconds since the last picture*

> **Your turn: set the clock.** This answer is a time, and your clock is not our clock. Take our number, and all the next steps are the same as in the book. So give the answer yourself: right after `nexti`, type `set $xmm0.v2_int64[0] = 0x3c888889` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff74ecf1490 <main.main_Next+28>:    call   0x7ff74ecf163e <GetFrameTime>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf1495     <main.main_Next+33>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3c888889, 0x0, 0x0, 0x0}, v2_double = {0x3c888889, 0x0}, v16_int8 = {0x89, 0x88, 0x88, 0x3c, 0x0 <repeats 12 times>}, v8_int16 = {0x8889, 0x3c88, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3c888889, 0x0, 0x0, 0x0}, v2_int64 = {0x3c888889, 0x0}, uint128 = 0x3c888889}
```

- **What:** It calls a function that we did not write: `GetFrameTime`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.01666667. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff74ecf1490` and is now `0x7ff74ecf1495`. The instruction is 5 bytes long (`e8 a9 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 61, line 76: `mulss xmm0, [Speed]`

*the way in this picture*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1495 <main.main_Next+33>:    mulss  xmm0,DWORD PTR [rip+0xa0b6c]        # 0x7ff74ed92009 <Speed>
(gdb) x/4xb 0x7ff74ed92009
0x7ff74ed92009 <Speed>:    0x00    0x00    0x96    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf149d     <main.main_Next+41>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed92009
0x7ff74ed92009 <Speed>:    0x00    0x00    0x96    0x43
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40a00001, 0x0, 0x0, 0x0}, v2_double = {0x40a00001, 0x0}, v16_int8 = {0x1, 0x0, 0xa0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x40a0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40a00001, 0x0, 0x0, 0x0}, v2_int64 = {0x40a00001, 0x0}, uint128 = 0x40a00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed92009`. That is the place that we call `Speed`. It calculates with the lowest float of each register: 0.01666667 × 300 = 5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff74ecf1495` and is now `0x7ff74ecf149d`. The instruction is 8 bytes long (`f3 0f 59 05 6c 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74ed92009` (`Speed`): `00 00 96 43`. The lowest byte stands first. Reading does not change them. As a float that is 300.

#### Step 39 of 61, line 77: `addss xmm0, [Left]`

*add it to the place*

```text
(gdb) x/i $rip
=> 0x7ff74ecf149d <main.main_Next+41>:    addss  xmm0,DWORD PTR [rip+0xa0b60]        # 0x7ff74ed92005 <Left>
(gdb) x/4xb 0x7ff74ed92005
0x7ff74ed92005 <Left>:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14a5     <main.main_Next+49>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed92005
0x7ff74ed92005 <Left>:    0x00    0x00    0x34    0x42
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed92005`. That is the place that we call `Left`. It calculates with the lowest float of each register: 5 + 45 = 50. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff74ecf149d` and is now `0x7ff74ecf14a5`. The instruction is 8 bytes long (`f3 0f 58 05 60 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74ed92005` (`Left`): `00 00 34 42`. The lowest byte stands first. Reading does not change them. As a float that is 45.

#### Step 40 of 61, line 78: `xorps xmm1, xmm1`

*the left edge is 0*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14a5 <main.main_Next+49>:    xorps  xmm1,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14a8     <main.main_Next+52>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm1` are 0 now.
- **Registers:**  `rip` was `0x7ff74ecf14a5` and is now `0x7ff74ecf14a8`. The instruction is 3 bytes long (`0f 57 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 61, line 79: `ucomiss xmm0, xmm1`

*is the ball too far left?*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14a8 <main.main_Next+52>:    ucomiss xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14ab     <main.main_Next+55>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares two floats: 50 and 0. The first one is larger. The answer is only in the flags: `ZF` = 0, `CF` = 0, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x7ff74ecf14a8` and is now `0x7ff74ecf14ab`. The instruction is 3 bytes long (`0f 2e c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. They had the same numbers before, so nothing looks different. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 61, line 80: `jb .main_Bounce`

*yes, turn around*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14ab <main.main_Next+55>:    jb     0x7ff74ecf14b6 <main.main_Bounce>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14ad     <main.main_Next+57>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff74ecf14ab` and is now `0x7ff74ecf14ad`. The instruction is 2 bytes long (`72 09`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 61, line 81: `ucomiss xmm0, [Edge]`

*is it too far right?*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14ad <main.main_Next+57>:    ucomiss xmm0,DWORD PTR [rip+0xa0b59]        # 0x7ff74ed9200d <Edge>
(gdb) x/4xb 0x7ff74ed9200d
0x7ff74ed9200d <Edge>:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14b4     <main.main_Next+64>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                * eflags 0x203              [ CF IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed9200d
0x7ff74ed9200d <Edge>:    0x00    0x00    0x16    0x44
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed9200d`. That is the place that we call `Edge`. It compares two floats: 50 and 600. The first one is smaller. The answer is only in the flags: `ZF` = 0, `CF` = 1, `PF` = 0. For floats we use the jumps without a sign, such as `ja` and `jb`.
- **Registers:**  `rip` was `0x7ff74ecf14ad` and is now `0x7ff74ecf14b4`. The instruction is 7 bytes long (`0f 2e 05 59 0b 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF`, `CF` and `PF` hold the answer. Changed: `CF` was 0 and is now 1. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74ed9200d` (`Edge`): `00 00 16 44`. The lowest byte stands first. Reading does not change them. As a float that is 600.

#### Step 44 of 61, line 82: `jbe .main_Keep`

*no, all is well*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14b4 <main.main_Next+64>:    jbe    0x7ff74ecf14d2 <main.main_Keep>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14d2     <main.main_Keep>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x203              [ CF IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x34
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It asks the flags: is it true that the first number was below or equal, without a sign? That is so when CF is 1 or ZF is 1. Right now `CF` = 1, `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Keep`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff74ecf14b4` and is now `0x7ff74ecf14d2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 61, line 89: `movss [Left], xmm0`

*keep the place*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14d2 <main.main_Keep>:    movss  DWORD PTR [rip+0xa0b2b],xmm0        # 0x7ff74ed92005 <Left>
(gdb) x/4xb 0x7ff74ed92005
0x7ff74ed92005 <Left>:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14da     <main.main_Keep+8>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x203              [ CF IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed92005
0x7ff74ed92005 <Left>:    0x00    0x00    0x48    0x42
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42480000, 0x0, 0x0, 0x0}, v2_double = {0x42480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4248, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42480000, 0x0, 0x0, 0x0}, v2_int64 = {0x42480000, 0x0}, uint128 = 0x42480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed92005`. That is the place that we call `Left`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Left]`. The number is 50.
- **Registers:**  `rip` was `0x7ff74ecf14d2` and is now `0x7ff74ecf14da`. The instruction is 8 bytes long (`f3 0f 11 05 2b 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff74ed92005` (`Left`) were `00 00 34 42` and are now `00 00 48 42`. The lowest byte stands first. As a float that is 50.

#### Step 46 of 61, line 90: `cvttss2si ecx, [Left]`

*column in whole pixels*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14da <main.main_Keep+8>:    cvttss2si ecx,DWORD PTR [rip+0xa0b23]        # 0x7ff74ed92005 <Left>
(gdb) x/4xb 0x7ff74ed92005
0x7ff74ed92005 <Left>:    0x00    0x00    0x48    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14e2     <main.main_Keep+16>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x203              [ CF IF ]
* rcx 0x32               50                     r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed92005
0x7ff74ed92005 <Left>:    0x00    0x00    0x48    0x42
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed92005`. That is the place that we call `Left`. It makes a whole number from the float 50. Everything behind the point is cut off, and `ecx` becomes 50.
- **Registers:**  `rcx` was `0x5ffdf0` and is now `0x32`. `rip` was `0x7ff74ecf14da` and is now `0x7ff74ecf14e2`. The instruction is 8 bytes long (`f3 0f 2c 0d 23 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74ed92005` (`Left`): `00 00 48 42`. The lowest byte stands first. Reading does not change them. As a float that is 50.

#### Step 47 of 61, line 91: `mov edx, 180`

*row*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14e2 <main.main_Keep+16>:    mov    edx,0xb4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14e7     <main.main_Keep+21>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x203              [ CF IF ]
  rcx 0x32               50                     r10 0x0                0                      cs     0x33               51
* rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It puts the number 180 (in hex `0xb4`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xb4`. `rip` was `0x7ff74ecf14e2` and is now `0x7ff74ecf14e7`. The instruction is 5 bytes long (`ba b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 61, line 92: `mov r8d, 40`

*width*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14e7 <main.main_Keep+21>:    mov    r8d,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x28               40                   * rip    0x7ff74ecf14ed     <main.main_Keep+27>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x203              [ CF IF ]
  rcx 0x32               50                     r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It puts the number 40 (in hex `0x28`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x28`. `rip` was `0x7ff74ecf14e7` and is now `0x7ff74ecf14ed`. The instruction is 6 bytes long (`41 b8 28 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 61, line 93: `mov r9d, 40`

*height*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14ed <main.main_Keep+27>:    mov    r9d,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x28               40                   * rip    0x7ff74ecf14f3     <main.main_Keep+33>
  rbx 0x7ff74edde910     140700156815632      * r9  0x28               40                     eflags 0x203              [ CF IF ]
  rcx 0x32               50                     r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It puts the number 40 (in hex `0x28`) into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x28`. `rip` was `0x7ff74ecf14ed` and is now `0x7ff74ecf14f3`. The instruction is 6 bytes long (`41 b9 28 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 61, line 94: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14f3 <main.main_Keep+33>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x39    0xff    0x88    0xff
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x28               40                   * rip    0x7ff74ecf14fb     <main.main_Keep+41>
  rbx 0x7ff74edde910     140700156815632        r9  0x28               40                     eflags 0x203              [ CF IF ]
  rcx 0x32               50                     r10 0x0                0                      cs     0x33               51
  rdx 0xb4               180                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x39    0xff    0x88    0xff
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff74ecf14f3` and is now `0x7ff74ecf14fb`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe70`: `39 ff 88 ff`. The same bytes stood there before, so nothing looks different.

#### Step 51 of 61, line 95: `call DrawRectangle`

*draw the ball*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14fb <main.main_Keep+41>:    call   0x7ff74ed30650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x95bd8f0          157014256            * rip    0x7ff74ecf1500     <main.main_Keep+46>
  rbx 0x7ff74edde910     140700156815632      * r9  0x95bd8f0          157014256            * eflags 0x206              [ PF IF ]
* rcx 0x7ff74edd64c8     140700156781768      * r10 0x9661070          157683824              cs     0x33               51
* rdx 0x95bd8f0          157014256              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x28, 0x0, 0x0, 0x0}, v2_double = {0x28, 0x0}, v16_int8 = {0x28, 0x0 <repeats 15 times>}, v8_int16 = {0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x28, 0x0, 0x0, 0x0}, v2_int64 = {0x28, 0x0}, uint128 = 0x28}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eb80000, 0x0, 0x0, 0x0}, v2_double = {0x3eb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3eb80000, 0x0}, uint128 = 0x3eb80000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x32` and is now `0x7ff74edd64c8`. `rdx` was `0xb4` and is now `0x95bd8f0`. `r8` was `0x28` and is now `0x95bd8f0`. `r9` was `0x28` and is now `0x95bd8f0`. `r10` was `0x0` and is now `0x9661070`. `rip` was `0x7ff74ecf14fb` and is now `0x7ff74ecf1500`. The instruction is 5 bytes long (`e8 50 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 61, line 96: `call EndDrawing`

*show the picture*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1500 <main.main_Keep+46>:    call   0x7ff74ecf15a9 <EndDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff74ecf1505     <main.main_Keep+51>
  rbx 0x7ff74edde910     140700156815632      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x70ee50           7401040              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x2be800           2877440                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x191, 0x17ea, 0xd436, 0x3fef, 0x191, 0x17ea, 0xd436, 0x3fef}, v8_half = {0x191, 0x17ea, 0xd436, 0x3fef, 0x191, 0x17ea, 0xd436, 0x3fef}, v4_float = {0x17ea0191, 0x3fefd436, 0x17ea0191, 0x3fefd436}, v2_double = {0x3fefd43617ea0191, 0x3fefd43617ea0191}, v16_int8 = {0x91, 0x1, 0xea, 0x17, 0x36, 0xd4, 0xef, 0x3f, 0x91, 0x1, 0xea, 0x17, 0x36, 0xd4, 0xef, 0x3f}, v8_int16 = {0x191, 0x17ea, 0xd436, 0x3fef, 0x191, 0x17ea, 0xd436, 0x3fef}, v4_int32 = {0x17ea0191, 0x3fefd436, 0x17ea0191, 0x3fefd436}, v2_int64 = {0x3fefd43617ea0191, 0x3fefd43617ea0191}, uint128 = 0x3fefd43617ea01913fefd43617ea0191}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x31d0, 0x7b20, 0xfbbd, 0x3faf, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x31d0, 0x7b20, 0xfbbd, 0x3faf, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x7b2031d0, 0x3faffbbd, 0x0, 0x0}, v2_double = {0x3faffbbd7b2031d0, 0x0}, v16_int8 = {0xd0, 0x31, 0x20, 0x7b, 0xbd, 0xfb, 0xaf, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x31d0, 0x7b20, 0xfbbd, 0x3faf, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x7b2031d0, 0x3faffbbd, 0x0, 0x0}, v2_int64 = {0x3faffbbd7b2031d0, 0x0}, uint128 = 0x3faffbbd7b2031d0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `EndDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff74edd64c8` and is now `0x70ee50`. `rdx` was `0x95bd8f0` and is now `0x0`. `r8` was `0x95bd8f0` and is now `0x0`. `r9` was `0x95bd8f0` and is now `0x0`. `r10` was `0x9661070` and is now `0x1`. `r11` was `0x246` and is now `0x2be800`. `rip` was `0x7ff74ecf1500` and is now `0x7ff74ecf1505`. The instruction is 5 bytes long (`e8 a4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 61, line 97: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1505 <main.main_Keep+51>:    jmp    0x7ff74ecf1474 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff74ecf1474     <main.main_Next>
  rbx 0x7ff74edde910     140700156815632        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x70ee50           7401040                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x2be800           2877440                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x48
0x7ff74ed92008 <Left+3>:    0x42    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff74ecf1505` and is now `0x7ff74ecf1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+102
(gdb) continue
```

#### Step 54 of 61, line 84: `maxss xmm0, xmm1`

*not farther than the left edge*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14b6 <main.main_Bounce>:    maxss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14ba     <main.main_Bounce+4>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x16
0x7ff74ed92008 <Left+3>:    0x44    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4000, 0x4417, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4000, 0x4417, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44174000, 0x0, 0x0, 0x0}, v2_double = {0x44174000, 0x0}, v16_int8 = {0x0, 0x40, 0x17, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x4000, 0x4417, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44174000, 0x0, 0x0, 0x0}, v2_int64 = {0x44174000, 0x0}, uint128 = 0x44174000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It compares 605 and 0, and keeps the larger one: 605.
- **Registers:**  `rip` was `0x7ff74ecf14b6` and is now `0x7ff74ecf14ba`. The instruction is 4 bytes long (`f3 0f 5f c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 61, line 85: `minss xmm0, [Edge]`

*not farther than the right edge*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14ba <main.main_Bounce+4>:    minss  xmm0,DWORD PTR [rip+0xa0b4b]        # 0x7ff74ed9200d <Edge>
(gdb) x/4xb 0x7ff74ed9200d
0x7ff74ed9200d <Edge>:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14c2     <main.main_Bounce+1…
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed9200d
0x7ff74ed9200d <Edge>:    0x00    0x00    0x16    0x44
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x16
0x7ff74ed92008 <Left+3>:    0x44    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44160000, 0x0, 0x0, 0x0}, v2_double = {0x44160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44160000, 0x0, 0x0, 0x0}, v2_int64 = {0x44160000, 0x0}, uint128 = 0x44160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed9200d`. That is the place that we call `Edge`. It compares 605 and 600, and keeps the smaller one: 600.
- **Registers:**  `rip` was `0x7ff74ecf14ba` and is now `0x7ff74ecf14c2`. The instruction is 8 bytes long (`f3 0f 5d 05 4b 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74ed9200d` (`Edge`): `00 00 16 44`. The lowest byte stands first. Reading does not change them. As a float that is 600.

#### Step 56 of 61, line 86: `subss xmm1, [Speed]`

*0 minus the speed*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14c2 <main.main_Bounce+12>:    subss  xmm1,DWORD PTR [rip+0xa0b3f]        # 0x7ff74ed92009 <Speed>
(gdb) x/4xb 0x7ff74ed92009
0x7ff74ed92009 <Speed>:    0x00    0x00    0x96    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14ca     <main.main_Bounce+2…
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed92009
0x7ff74ed92009 <Speed>:    0x00    0x00    0x96    0x43
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x16
0x7ff74ed92008 <Left+3>:    0x44    0x00    0x00    0x96    0x43    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3960000, 0x0, 0x0, 0x0}, v2_double = {0xc3960000, 0x0}, v16_int8 = {0x0, 0x0, 0x96, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3960000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3960000, 0x0}, uint128 = 0xc3960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed92009`. That is the place that we call `Speed`. It calculates with the lowest float of each register: 0 − 300 = -300. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff74ecf14c2` and is now `0x7ff74ecf14ca`. The instruction is 8 bytes long (`f3 0f 5c 0d 3f 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff74ed92009` (`Speed`): `00 00 96 43`. The lowest byte stands first. Reading does not change them. As a float that is 300.

#### Step 57 of 61, line 87: `movss [Speed], xmm1`

*turns it around*

```text
(gdb) x/i $rip
=> 0x7ff74ecf14ca <main.main_Bounce+20>:    movss  DWORD PTR [rip+0xa0b37],xmm1        # 0x7ff74ed92009 <Speed>
(gdb) x/4xb 0x7ff74ed92009
0x7ff74ed92009 <Speed>:    0x00    0x00    0x96    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf14d2     <main.main_Keep>
  rbx 0x7ff74edde910     140700156815632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/4xb 0x7ff74ed92009
0x7ff74ed92009 <Speed>:    0x00    0x00    0x96    0xc3
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x00    0x16
0x7ff74ed92008 <Left+3>:    0x44    0x00    0x00    0x96    0xc3    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3960000, 0x0, 0x0, 0x0}, v2_double = {0xc3960000, 0x0}, v16_int8 = {0x0, 0x0, 0x96, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3960000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3960000, 0x0}, uint128 = 0xc3960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff74ed92009`. That is the place that we call `Speed`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Speed]`. The number is -300.
- **Registers:**  `rip` was `0x7ff74ecf14ca` and is now `0x7ff74ecf14d2`. The instruction is 8 bytes long (`f3 0f 11 0d 37 0b 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff74ed92009` (`Speed`) were `00 00 96 43` and are now `00 00 96 c3`. The lowest byte stands first. As a float that is -300.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. Type:

```powershell
(gdb) tbreak *main+43
(gdb) continue
(gdb) set $eflags &= ~0x40
(gdb) tbreak *main+186
(gdb) continue
```

#### Step 58 of 61, line 99: `call CloseWindow`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff74ecf150a <main.main_Close>:    call   0x7ff74ed12c50 <CloseWindow>
(gdb) nexti
[Thread 24172.0x2130 exited with code 0]
[Thread 24172.0x5a10 exited with code 1]
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf150f     <main.main_Pop_Regi…
  rbx 0x7ff74edde910     140700156815632        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x3                3                    * r10 0x7ff74ed9f6e3     140700156557027        cs     0x33               51
* rdx 0x7ff74ed9f6e3     140700156557027      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x80    0xcf
0x7ff74ed92008 <Left+3>:    0x43    0x00    0x00    0x96    0xc3    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `CloseWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x70ee50` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff74ed9f6e3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x97` and is now `0x7ff74ed9f6e3`. `r11` was `0x2be800` and is now `0x246`. `rip` was `0x7ff74ecf150a` and is now `0x7ff74ecf150f`. The instruction is 5 bytes long (`e8 41 17 02 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 61, line 101: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff74ecf150f <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf1511     <main.main_Pop_Regi…
  rbx 0x7ff74edde910     140700156815632        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff74ed9f6e3     140700156557027        cs     0x33               51
  rdx 0x7ff74ed9f6e3     140700156557027        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff74edde910
0x5ffe60:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe70:    0x00000000ff88ff39    0x00007ff74edde910
0x5ffe80:    0x0000000000000001    0x00007ff74ecf10c9
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x80    0xcf
0x7ff74ed92008 <Left+3>:    0x43    0x00    0x00    0x96    0xc3    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff74ecf150f` and is now `0x7ff74ecf1511`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 61, line 102: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1511 <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf1515     <main.main_Pop_Regi…
  rbx 0x7ff74edde910     140700156815632        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff74ed9f6e3     140700156557027        cs     0x33               51
  rdx 0x7ff74ed9f6e3     140700156557027        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff74ecf10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff74ed8f5c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x80    0xcf
0x7ff74ed92008 <Left+3>:    0x43    0x00    0x00    0x96    0xc3    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff74ecf1511` and is now `0x7ff74ecf1515`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 61 of 61, line 103: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff74ecf1515 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74ecf10c9     <__tmainCRTStartup+…
  rbx 0x7ff74edde910     140700156815632        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff74ed9f6e3     140700156557027        cs     0x33               51
  rdx 0x7ff74ed9f6e3     140700156557027        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6d8c30           7179312                es     0x2b               43
  rbp 0x7ff74edde918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6d87c0           7178176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff74ed8f5c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/17xb 0x7ff74ed92000
0x7ff74ed92000 <__data_start__>:    0x42    0x61    0x6c    0x6c    0x00    0x00    0x80    0xcf
0x7ff74ed92008 <Left+3>:    0x43    0x00    0x00    0x96    0xc3    0x00    0x00    0x16
0x7ff74ed92010 <Edge+3>:    0x44
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff74ecf10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff74ecf1515` and is now `0x7ff74ecf10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 cf 4e f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `press.asm`: the source code

```nasm
;
; FILE: press.asm
;
; DESCRIPTION:
; Two ways to ask for a key.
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
extern IsKeyDown                                                ; asks if a key is held down
extern IsKeyPressed                                             ; asks if a key was just pressed
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green
GOLD                          equ 0xFF32BEFA                    ; warm yellow
SPACE                         equ 32                            ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Press", 0                                          ; title of the window
Held:
  dd        0                                                   ; pictures with the key down
Pressed:
  dd        0                                                   ; how often it was pressed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the space bar in two ways.
;
; @details The upper row counts pictures, the lower one counts presses.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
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
  mov       ecx, SPACE                                          ; load the key
  call      IsKeyDown                                           ; is it held down?
  movzx     eax, al                                             ; 0 or 1
  add       [Held], eax                                         ; count the picture
  mov       ecx, SPACE                                          ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  movzx     eax, al                                             ; 0 or 1
  add       [Pressed], eax                                      ; count the press
  xor       ebx, ebx                                            ; begin with mark 0
.main_Upper:
  cmp       ebx, [Held]                                         ; compare with the counter
  jge       .main_Upper_Done                                    ; all are drawn
  imul      ecx, ebx, 12                                        ; 12 pixels for each mark
  add       ecx, 40                                             ; the first one begins here
  mov       edx, 100                                            ; load the row
  mov       r8d, 8                                              ; load the width
  mov       r9d, 60                                             ; load the height
  mov       dword [rsp+32], GOLD                                ; load the color
  call      DrawRectangle                                       ; draw one mark
  inc       ebx                                                 ; go to the next one
  jmp       .main_Upper                                         ; repeat
.main_Upper_Done:
  xor       ebx, ebx                                            ; begin with mark 0
.main_Lower:
  cmp       ebx, [Pressed]                                      ; compare with the counter
  jge       .main_Lower_Done                                    ; all are drawn
  imul      ecx, ebx, 12                                        ; 12 pixels for each mark
  add       ecx, 40                                             ; the first one begins here
  mov       edx, 220                                            ; load the row
  mov       r8d, 8                                              ; load the width
  mov       r9d, 60                                             ; load the height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw one mark
  inc       ebx                                                 ; go to the next one
  jmp       .main_Lower                                         ; repeat
.main_Lower_Done:
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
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
| 20       | `extern IsKeyDown`          | `IsKeyDown` is not in this file. The linker finds it in a library. |
| 21       | `extern IsKeyPressed`       | `IsKeyPressed` is not in this file. The linker finds it in a library. |
| 22       | `extern SetTargetFPS`       | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 23       | `extern WindowShouldClose`  | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 25       | `global main`               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 27       | `WIDTH equ 640`             | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `HEIGHT equ 400`            | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `NIGHT equ 0xFF0E0C08`      | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 30       | `GREEN equ 0xFF88FF39`      | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 31       | `GOLD equ 0xFF32BEFA`       | It gives a number a name: `GOLD` means `0xFF32BEFA` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 32       | `SPACE equ 32`              | It gives a number a name: `SPACE` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 38       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 39       | `Title:`                    | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 40       | `db "Press", 0`             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 41       | `Held:`                     | A name for the memory that follows. In the code, `Held` is the address of its first byte, and `[Held]` is what lies there. |
| 42       | `dd 0`                      | It writes a number into memory. `dd` means 4 bytes for each number. |
| 43       | `Pressed:`                  | A name for the memory that follows. In the code, `Pressed` is the address of its first byte, and `[Pressed]` is what lies there. |
| 44       | `dd 0`                      | It writes a number into memory. `dd` means 4 bytes for each number. |
| 50       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `main:`                     | The function `main` begins here. What it does: Counts the space bar in two ways. |
| 61       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 62       | `push rbx`                  | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `sub rsp, 48`               | It makes `rsp` 48 smaller. That takes 48 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `mov ecx, WIDTH`            | It puts the number `WIDTH` (that is 640) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 65       | `mov edx, HEIGHT`           | It puts the number `HEIGHT` (that is 400) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 66       | `lea r8, [Title]`           | It works out the address of `Title` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `call InitWindow`           | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. |
| 68       | `mov ecx, 60`               | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 69       | `call SetTargetFPS`         | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. |
| 70       | `.main_Next:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 71       | `call WindowShouldClose`    | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. |
| 72       | `test al, al`               | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 73       | `jnz .main_Close`           | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 74       | `call BeginDrawing`         | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. |
| 75       | `mov ecx, NIGHT`            | It puts the number `NIGHT` (that is 0xFF0E0C08) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 76       | `call ClearBackground`      | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. |
| 77       | `mov ecx, SPACE`            | It puts the number `SPACE` (that is 32) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 78       | `call IsKeyDown`            | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 79       | `movzx eax, al`             | It copies the number in `al` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 80       | `add [Held], eax`           | It adds the number in `eax` to the memory at the place that is called `Held` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 81       | `mov ecx, SPACE`            | It puts the number `SPACE` (that is 32) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 82       | `call IsKeyPressed`         | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. |
| 83       | `movzx eax, al`             | It copies the number in `al` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 84       | `add [Pressed], eax`        | It adds the number in `eax` to the memory at the place that is called `Pressed` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 85       | `xor ebx, ebx`              | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 86       | `.main_Upper:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Upper`. |
| 87       | `cmp ebx, [Held]`           | It compares the number in `ebx` (4 bytes) with the number in memory at the place that is called `Held`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 88       | `jge .main_Upper_Done`      | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.main_Upper_Done`. If no, it simply goes on with the next line. |
| 89       | `imul ecx, ebx, 12`         | It multiplies the number in `ebx` by 12 and puts the product into `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. CF and OF become 1 if the product does not fit. |
| 90       | `add ecx, 40`               | It adds the number 40 to `ecx` (4 bytes). The sum stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 91       | `mov edx, 100`              | It puts the number 100 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 92       | `mov r8d, 8`                | It puts the number 8 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 93       | `mov r9d, 60`               | It puts the number 60 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 94       | `mov dword [rsp+32], GOLD`  | It copies the number `GOLD` (that is 0xFF32BEFA) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 95       | `call DrawRectangle`        | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 96       | `inc ebx`                   | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 97       | `jmp .main_Upper`           | It jumps to `.main_Upper`, always, without a question. The program goes on there. No flag changes. |
| 98       | `.main_Upper_Done:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Upper_Done`. |
| 99       | `xor ebx, ebx`              | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 100      | `.main_Lower:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Lower`. |
| 101      | `cmp ebx, [Pressed]`        | It compares the number in `ebx` (4 bytes) with the number in memory at the place that is called `Pressed`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 102      | `jge .main_Lower_Done`      | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.main_Lower_Done`. If no, it simply goes on with the next line. |
| 103      | `imul ecx, ebx, 12`         | It multiplies the number in `ebx` by 12 and puts the product into `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. CF and OF become 1 if the product does not fit. |
| 104      | `add ecx, 40`               | It adds the number 40 to `ecx` (4 bytes). The sum stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 105      | `mov edx, 220`              | It puts the number 220 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 106      | `mov r8d, 8`                | It puts the number 8 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 107      | `mov r9d, 60`               | It puts the number 60 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 108      | `mov dword [rsp+32], GREEN` | It copies the number `GREEN` (that is 0xFF88FF39) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 109      | `call DrawRectangle`        | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 110      | `inc ebx`                   | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 111      | `jmp .main_Lower`           | It jumps to `.main_Lower`, always, without a question. The program goes on there. No flag changes. |
| 112      | `.main_Lower_Done:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Lower_Done`. |
| 113      | `call EndDrawing`           | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. |
| 114      | `jmp .main_Next`            | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 115      | `.main_Close:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 116      | `call CloseWindow`          | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. |
| 117      | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 118      | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 119      | `add rsp, 48`               | It adds 48 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 120      | `pop rbx`                   | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 121      | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `press` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK068
PS> nasm -f win64 press.asm
PS> gcc press.obj -o press.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> gdb -q .\press.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff79b711450 in main ()
(gdb) x/i $rip
=> 0x7ff79b711450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 68 press
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 196, line 62: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff79b711450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff79b7fea50     140701442501200        r8  0xefa00            981504               * rip    0x7ff79b711451     <main+1>
  rbx 0x7ff79b7fe910     140701442500880        r9  0xe9e58            958040                 eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfb55ef9f8772     276346511001458        cs     0x33               51
  rdx 0xe8d00            953600                 r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff79b7af600
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff79b7fe910` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff79b711450` and is now `0x7ff79b711451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `10 e9 7f 9b f7 7f 00 00`. As a number that is `0x7ff79b7fe910`.

#### Step 2 of 196, line 63: `sub rsp, 48`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff79b711451 <main+1>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff79b7fea50     140701442501200        r8  0xefa00            981504               * rip    0x7ff79b711455     <main+5>
  rbx 0x7ff79b7fe910     140701442500880        r9  0xe9e58            958040                 eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfb55ef9f8772     276346511001458        cs     0x33               51
  rdx 0xe8d00            953600                 r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff79b7fe910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 48 = 6291024 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe50`. `rip` was `0x7ff79b711451` and is now `0x7ff79b711455`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 196, line 64: `mov ecx, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff79b711455 <main+5>:    mov    ecx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ff79b7fea50     140701442501200        r8  0xefa00            981504               * rip    0x7ff79b71145a     <main+10>
  rbx 0x7ff79b7fe910     140701442500880        r9  0xe9e58            958040                 eflags 0x206              [ PF IF ]
* rcx 0x280              640                    r10 0xfb55ef9f8772     276346511001458        cs     0x33               51
  rdx 0xe8d00            953600                 r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff79b7fe910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It puts the number 640 (in hex `0x280`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x280`. `rip` was `0x7ff79b711455` and is now `0x7ff79b71145a`. The instruction is 5 bytes long (`b9 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 196, line 65: `mov edx, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff79b71145a <main+10>:    mov    edx,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ff79b7fea50     140701442501200        r8  0xefa00            981504               * rip    0x7ff79b71145f     <main+15>
  rbx 0x7ff79b7fe910     140701442500880        r9  0xe9e58            958040                 eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0xfb55ef9f8772     276346511001458        cs     0x33               51
* rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff79b7fe910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It puts the number 400 (in hex `0x190`) into `edx`. That fills 4 bytes. Before, `edx` held `0xe8d00`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xe8d00` and is now `0x190`. `rip` was `0x7ff79b71145a` and is now `0x7ff79b71145f`. The instruction is 5 bytes long (`ba 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 196, line 66: `lea r8, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff79b71145f <main+15>:    lea    r8,[rip+0xa0b9a]        # 0x7ff79b7b2000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff79b7fea50     140701442501200      * r8  0x7ff79b7b2000     140701442187264      * rip    0x7ff79b711466     <main+22>
  rbx 0x7ff79b7fe910     140701442500880        r9  0xe9e58            958040                 eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0xfb55ef9f8772     276346511001458        cs     0x33               51
  rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff79b7fe910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff79b7b2000` goes into `r8`. This is the address of `Title`.
- **Registers:**  `r8` was `0xefa00` and is now `0x7ff79b7b2000`. `rip` was `0x7ff79b71145f` and is now `0x7ff79b711466`. The instruction is 7 bytes long (`4c 8d 05 9a 0b 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 196, line 67: `call InitWindow`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff79b711466 <main+22>:    call   0x7ff79b711540 <InitWindow>
(gdb) nexti
[New Thread 26712.0x5be0]
[New Thread 26712.0x2880]
[New Thread 26712.0x44f0]
[New Thread 26712.0x5494]
[Thread 26712.0x5494 exited with code 0]
[New Thread 26712.0x3d3c]
[New Thread 26712.0x4638]
[New Thread 26712.0x113c]
[New Thread 26712.0x67c8]
[Thread 26712.0x67c8 exited with code 0]
[Thread 26712.0x3d3c exited with code 1]
[New Thread 26712.0x2cd8]
[New Thread 26712.0x5f8c]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff79b71146b     <main+27>
  rbx 0x7ff79b7fe910     140701442500880      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x78dde6e5fd29f055 8709371129873690709  * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff79b7fe910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `InitWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff79b7fea50` and is now `0xf893a2eefb32555e`. `rcx` was `0x280` and is now `0x78dde6e5fd29f055`. `rdx` was `0x190` and is now `0x71c18690`. `r8` was `0x7ff79b7b2000` and is now `0xe3830d20`. `r9` was `0xe9e58` and is now `0xbeeb8da01859f727`. `r10` was `0xfb55ef9f8772` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff79b711466` and is now `0x7ff79b71146b`. The instruction is 5 bytes long (`e8 d5 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 196, line 68: `mov ecx, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x7ff79b71146b <main+27>:    mov    ecx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff79b711470     <main+32>
  rbx 0x7ff79b7fe910     140701442500880        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff79b7fe910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xfd29f055`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x7ff79b71146b` and is now `0x7ff79b711470`. The instruction is 5 bytes long (`b9 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 196, line 69: `call SetTargetFPS`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x7ff79b711470 <main+32>:    call   0x7ff79b711678 <SetTargetFPS>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff79b711475     <main.main_Next>
  rbx 0x7ff79b7fe910     140701442500880        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff79b7fe910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `SetTargetFPS`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff79b711470` and is now `0x7ff79b711475`. The instruction is 5 bytes long (`e8 03 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 196, line 71: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff79b711475 <main.main_Next>:    call   0x7ff79b7115b5 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff79b71147a     <main.main_Next+5>
  rbx 0x7ff79b7fe910     140701442500880        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x3c               60                   * r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff79b7fe910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x1`. `rip` was `0x7ff79b711475` and is now `0x7ff79b71147a`. The instruction is 5 bytes long (`e8 3b 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 196, line 72: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff79b71147a <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff79b71147c     <main.main_Next+7>
  rbx 0x7ff79b7fe910     140701442500880        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff79b7fe910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff79b71147a` and is now `0x7ff79b71147c`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 196, line 73: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff79b71147c <main.main_Next+7>:    jne    0x7ff79b711525 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff79b711482     <main.main_Next+13>
  rbx 0x7ff79b7fe910     140701442500880        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff79b7fe910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff79b71147c` and is now `0x7ff79b711482`. The instruction is 6 bytes long (`0f 85 a3 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 196, line 74: `call BeginDrawing`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff79b711482 <main.main_Next+13>:    call   0x7ff79b72ace0 <BeginDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x5ffd50           6290768              * r8  0x5ffcd0           6290640              * rip    0x7ff79b711487     <main.main_Next+18>
  rbx 0x7ff79b7fe910     140701442500880      * r9  0x7ff79b7f6518     140701442467096      * eflags 0x206              [ PF IF ]
* rcx 0x5ffd50           6290768                r10 0x1                1                      cs     0x33               51
* rdx 0x5ffd10           6290704              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff79b7fe910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `BeginDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5ffd50`. `rcx` was `0x3c` and is now `0x5ffd50`. `rdx` was `0x71c18690` and is now `0x5ffd10`. `r8` was `0xe3830d20` and is now `0x5ffcd0`. `r9` was `0xbeeb8da01859f727` and is now `0x7ff79b7f6518`. `r11` was `0x94d049bb133111eb` and is now `0x5ac3750595`. `rip` was `0x7ff79b711482` and is now `0x7ff79b711487`. The instruction is 5 bytes long (`e8 59 98 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 196, line 75: `mov ecx, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff79b711487 <main.main_Next+18>:    mov    ecx,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x5ffd50           6290768                r8  0x5ffcd0           6290640              * rip    0x7ff79b71148c     <main.main_Next+23>
  rbx 0x7ff79b7fe910     140701442500880        r9  0x7ff79b7f6518     140701442467096        eflags 0x206              [ PF IF ]
* rcx 0xff0e0c08         4279110664             r10 0x1                1                      cs     0x33               51
  rdx 0x5ffd10           6290704                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff79b7fe910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It puts the number `0xff0e0c08` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd50`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd50` and is now `0xff0e0c08`. `rip` was `0x7ff79b711487` and is now `0x7ff79b71148c`. The instruction is 5 bytes long (`b9 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 196, line 76: `call ClearBackground`

*fill the window*

```text
(gdb) x/i $rip
=> 0x7ff79b71148c <main.main_Next+23>:    call   0x7ff79b72ac70 <ClearBackground>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b711491     <main.main_Next+28>
  rbx 0x7ff79b7fe910     140701442500880      * r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x5ffdf0           6290928              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `ClearBackground`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5ffd50` and is now `0x0`. `rcx` was `0xff0e0c08` and is now `0x5ffdf0`. `rdx` was `0x5ffd10` and is now `0x0`. `r8` was `0x5ffcd0` and is now `0x7ffffffffffffffc`. `r9` was `0x7ff79b7f6518` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ac3750595` and is now `0x246`. `rip` was `0x7ff79b71148c` and is now `0x7ff79b711491`. The instruction is 5 bytes long (`e8 df 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 196, line 77: `mov ecx, SPACE`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff79b711491 <main.main_Next+28>:    mov    ecx,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b711496     <main.main_Next+33>
  rbx 0x7ff79b7fe910     140701442500880        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x20               32                     r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It puts the number 32 (in hex `0x20`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdf0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdf0` and is now `0x20`. `rip` was `0x7ff79b711491` and is now `0x7ff79b711496`. The instruction is 5 bytes long (`b9 20 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 196, line 78: `call IsKeyDown`

*is it held down?*

```text
(gdb) x/i $rip
=> 0x7ff79b711496 <main.main_Next+33>:    call   0x7ff79b711604 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b71149b     <main.main_Next+38>
  rbx 0x7ff79b7fe910     140701442500880        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                   * r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                    * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x7ff79b7b2058`. `r11` was `0x246` and is now `0x1`. `rip` was `0x7ff79b711496` and is now `0x7ff79b71149b`. The instruction is 5 bytes long (`e8 69 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 196, line 79: `movzx eax, al`

*0 or 1*

```text
(gdb) x/i $rip
=> 0x7ff79b71149b <main.main_Next+38>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b71149e     <main.main_Next+41>
  rbx 0x7ff79b7fe910     140701442500880        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff79b71149b` and is now `0x7ff79b71149e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 196, line 80: `add [Held], eax`

*count the picture*

```text
(gdb) x/i $rip
=> 0x7ff79b71149e <main.main_Next+41>:    add    DWORD PTR [rip+0xa0b62],eax        # 0x7ff79b7b2006 <Held>
(gdb) x/4xb 0x7ff79b7b2006
0x7ff79b7b2006 <Held>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b7114a4     <main.main_Next+47>
  rbx 0x7ff79b7fe910     140701442500880        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/4xb 0x7ff79b7b2006
0x7ff79b7b2006 <Held>:    0x00    0x00    0x00    0x00
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff79b7b2006`. That is the place that we call `Held`. The memory at `[Held]` held `0`. `eax` holds `0`. The processor calculates 0 + 0 = 0 and puts the result into the memory at `[Held]`.
- **Registers:**  `rip` was `0x7ff79b71149e` and is now `0x7ff79b7114a4`. The instruction is 6 bytes long (`01 05 62 0b 0a 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff79b7b2006` (`Held`): `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 19 of 196, line 81: `mov ecx, SPACE`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff79b7114a4 <main.main_Next+47>:    mov    ecx,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b7114a9     <main.main_Next+52>
  rbx 0x7ff79b7fe910     140701442500880        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It puts the number 32 (in hex `0x20`) into `ecx`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff79b7114a4` and is now `0x7ff79b7114a9`. The instruction is 5 bytes long (`b9 20 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 196, line 82: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff79b7114a9 <main.main_Next+52>:    call   0x7ff79b711634 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b7114ae     <main.main_Next+57>
  rbx 0x7ff79b7fe910     140701442500880        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff79b7114a9` and is now `0x7ff79b7114ae`. The instruction is 5 bytes long (`e8 86 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 196, line 83: `movzx eax, al`

*0 or 1*

```text
(gdb) x/i $rip
=> 0x7ff79b7114ae <main.main_Next+57>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b7114b1     <main.main_Next+60>
  rbx 0x7ff79b7fe910     140701442500880        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff79b7114ae` and is now `0x7ff79b7114b1`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 196, line 84: `add [Pressed], eax`

*count the press*

```text
(gdb) x/i $rip
=> 0x7ff79b7114b1 <main.main_Next+60>:    add    DWORD PTR [rip+0xa0b53],eax        # 0x7ff79b7b200a <Pressed>
(gdb) x/4xb 0x7ff79b7b200a
0x7ff79b7b200a <Pressed>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b7114b7     <main.main_Next+66>
  rbx 0x7ff79b7fe910     140701442500880        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/4xb 0x7ff79b7b200a
0x7ff79b7b200a <Pressed>:    0x00    0x00    0x00    0x00
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff79b7b200a`. That is the place that we call `Pressed`. The memory at `[Pressed]` held `0`. `eax` holds `0`. The processor calculates 0 + 0 = 0 and puts the result into the memory at `[Pressed]`.
- **Registers:**  `rip` was `0x7ff79b7114b1` and is now `0x7ff79b7114b7`. The instruction is 6 bytes long (`01 05 53 0b 0a 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff79b7b200a` (`Pressed`): `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 23 of 196, line 85: `xor ebx, ebx`

*begin with mark 0*

```text
(gdb) x/i $rip
=> 0x7ff79b7114b7 <main.main_Next+66>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b7114b9     <main.main_Upper>
* rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0x9b7fe910`.
- **Registers:**  `rbx` was `0x7ff79b7fe910` and is now `0x0`. `rip` was `0x7ff79b7114b7` and is now `0x7ff79b7114b9`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 196, line 87: `cmp ebx, [Held]`

*compare with the counter*

```text
(gdb) x/i $rip
=> 0x7ff79b7114b9 <main.main_Upper>:    cmp    ebx,DWORD PTR [rip+0xa0b47]        # 0x7ff79b7b2006 <Held>
(gdb) x/4xb 0x7ff79b7b2006
0x7ff79b7b2006 <Held>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b7114bf     <main.main_Upper+6>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/4xb 0x7ff79b7b2006
0x7ff79b7b2006 <Held>:    0x00    0x00    0x00    0x00
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff79b7b2006`. That is the place that we call `Held`. `cmp` compares `ebx`, which holds `0`, with the memory at `[Held]`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff79b7114b9` and is now `0x7ff79b7114bf`. The instruction is 6 bytes long (`3b 1d 47 0b 0a 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff79b7b2006` (`Held`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 25 of 196, line 88: `jge .main_Upper_Done`

*all are drawn*

```text
(gdb) x/i $rip
=> 0x7ff79b7114bf <main.main_Upper+6>:    jge    0x7ff79b7114e9 <main.main_Upper_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b7114e9     <main.main_Upper_Do…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Upper_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff79b7114bf` and is now `0x7ff79b7114e9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 196, line 99: `xor ebx, ebx`

*begin with mark 0*

```text
(gdb) x/i $rip
=> 0x7ff79b7114e9 <main.main_Upper_Done>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b7114eb     <main.main_Lower>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff79b7114e9` and is now `0x7ff79b7114eb`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 196, line 101: `cmp ebx, [Pressed]`

*compare with the counter*

```text
(gdb) x/i $rip
=> 0x7ff79b7114eb <main.main_Lower>:    cmp    ebx,DWORD PTR [rip+0xa0b19]        # 0x7ff79b7b200a <Pressed>
(gdb) x/4xb 0x7ff79b7b200a
0x7ff79b7b200a <Pressed>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b7114f1     <main.main_Lower+6>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/4xb 0x7ff79b7b200a
0x7ff79b7b200a <Pressed>:    0x00    0x00    0x00    0x00
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff79b7b200a`. That is the place that we call `Pressed`. `cmp` compares `ebx`, which holds `0`, with the memory at `[Pressed]`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff79b7114eb` and is now `0x7ff79b7114f1`. The instruction is 6 bytes long (`3b 1d 19 0b 0a 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff79b7b200a` (`Pressed`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 28 of 196, line 102: `jge .main_Lower_Done`

*all are drawn*

```text
(gdb) x/i $rip
=> 0x7ff79b7114f1 <main.main_Lower+6>:    jge    0x7ff79b71151b <main.main_Lower_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff79b71151b     <main.main_Lower_Do…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff79b7b2058     140701442187352        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Lower_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff79b7114f1` and is now `0x7ff79b71151b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 196, line 113: `call EndDrawing`

*show the picture*

```text
(gdb) x/i $rip
=> 0x7ff79b71151b <main.main_Lower_Done>:    call   0x7ff79b7115c9 <EndDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff79b711520     <main.main_Lower_Do…
  rbx 0x0                0                    * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x14a6d0           1353424              * r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                    * r11 0x2e4800           3033088                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `EndDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x20` and is now `0x14a6d0`. `r8` was `0x7ffffffffffffffc` and is now `0x0`. `r9` was `0x10000` and is now `0x0`. `r10` was `0x7ff79b7b2058` and is now `0xc1f0`. `r11` was `0x1` and is now `0x2e4800`. `rip` was `0x7ff79b71151b` and is now `0x7ff79b711520`. The instruction is 5 bytes long (`e8 a9 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 196, line 114: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff79b711520 <main.main_Lower_Done+5>:    jmp    0x7ff79b711475 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff79b711475     <main.main_Next>
  rbx 0x0                0                      r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x14a6d0           1353424                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x2e4800           3033088                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff79b711520` and is now `0x7ff79b711475`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 196, line 71: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff79b711475 <main.main_Next>:    call   0x7ff79b7115b5 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff79b71147a     <main.main_Next+5>
  rbx 0x0                0                      r9  0x0                0                    * eflags 0x293              [ CF AF SF IF ]
  rcx 0x14a6d0           1353424              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x2e4800           3033088                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8d00            953600                 es     0x2b               43
  rbp 0x7ff79b7fe918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xe8890            952464                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff700004100    0x00007ff79b7fe910
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff79b7fe910
0x5ffe80:    0x00007ff79b7fe910    0x00007ff79b7110c9
(gdb) x/14xb 0x7ff79b7b2000
0x7ff79b7b2000 <__data_start__>:    0x50    0x72    0x65    0x73    0x73    0x00    0x00    0x00
0x7ff79b7b2008 <Held+2>:    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0xc1f0` and is now `0x2`. `rip` was `0x7ff79b711475` and is now `0x7ff79b71147a`. The instruction is 5 bytes long (`e8 3b 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 31 of the 196 steps of `press`.** You find all of them in the extra book [48-time.pdf](../textbook/steps/48-time.pdf).

---

## More Programs

The extra book [48-time.pdf](../textbook/steps/48-time.pdf) shows the steps of the other programs of this chapter, too: `blink` (589), `broken` (28), `chase` (209), `diagonal` (169), `door` (198), `fixed` (28).

[Back to Week 68](WEEK068.md)
