# Week 71a: Every Line and Every Step in GDB

This is the second notebook of [Week 71](WEEK071.md), *The 3D Engine: The Plan, Many Files and the First Window*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `empty.asm`: the source code

```nasm
;
; FILE: empty.asm
;
; DESCRIPTION:
; The smallest program with our engine.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawText                                                 ; draws text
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
  db        "My engine", 0                                      ; title of the window
Hello:
  db        "Here will be a world", 0                           ; text in the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens a window with the engine and writes a line.
;
; @details Four calls are enough for the whole life of a window.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  lea       rcx, [Hello]                                        ; load address of the text
  mov       edx, 190                                            ; load X
  mov       r8d, 190                                            ; load Y
  mov       r9d, 24                                             ; load the size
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

| **Line** | **Code**                       | **What it does**                                             |
| -------- | ------------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`                  | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`        | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Close_Screen`          | `Close_Screen` is not in this file. The linker finds it in another file. |
| 17       | `extern DrawText`              | `DrawText` is not in this file. The linker finds it in a library. |
| 18       | `extern Next_Picture`          | `Next_Picture` is not in this file. The linker finds it in another file. |
| 19       | `extern Open_Screen`           | `Open_Screen` is not in this file. The linker finds it in another file. |
| 20       | `extern Show_Picture`          | `Show_Picture` is not in this file. The linker finds it in another file. |
| 22       | `global main`                  | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 28       | `section .data`                | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `Title:`                       | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 30       | `db "My engine", 0`            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Hello:`                       | A name for the memory that follows. In the code, `Hello` is the address of its first byte, and `[Hello]` is what lies there. |
| 32       | `db "Here will be a world", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `section .text`                | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `main:`                        | The function `main` begins here. What it does: Opens a window with the engine and writes a line. |
| 49       | `.main_Push_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 50       | `sub rsp, 56`                  | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 51       | `lea rcx, [Title]`             | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 52       | `call Open_Screen`             | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 53       | `.main_Next:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 54       | `call Next_Picture`            | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 55       | `test eax, eax`                | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 56       | `jz .main_Close`               | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 57       | `lea rcx, [Hello]`             | It works out the address of `Hello` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `mov edx, 190`                 | It puts the number 190 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 59       | `mov r8d, 190`                 | It puts the number 190 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 60       | `mov r9d, 24`                  | It puts the number 24 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 61       | `mov dword [rsp+32], GREEN`    | It copies the number `GREEN` (that is 0xFF88FF39) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 62       | `call DrawText`                | It calls the function `DrawText`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawText`. When `DrawText` is done, its `ret` comes back to the next line. What `DrawText` does: draws text. |
| 63       | `call Show_Picture`            | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 64       | `jmp .main_Next`               | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 65       | `.main_Close:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 66       | `call Close_Screen`            | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 67       | `.main_Pop_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 68       | `xor eax, eax`                 | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 69       | `add rsp, 56`                  | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 70       | `ret`                          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `empty` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK071
PS> ..\engine\build.ps1 empty
Built: empty.exe
PS> gdb -q .\empty.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff779b41450 in main ()
(gdb) x/i $rip
=> 0x7ff779b41450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 71 empty
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 21, line 50: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff779b41450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff779ed35d0     140700879238608        r8  0x78eb20           7924512              * rip    0x7ff779b41454     <main+4>
  rbx 0x7ff779ed3490     140700879238288        r9  0x77f4b8           7861432                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x50083f3dfd39     87996350987577         cs     0x33               51
  rdx 0x77e360           7856992                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff779b41450` and is now `0x7ff779b41454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 21, line 51: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff779b41454 <main+4>:    lea    rcx,[rip+0x119ba5]        # 0x7ff779c5b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff779ed35d0     140700879238608        r8  0x78eb20           7924512              * rip    0x7ff779b4145b     <main+11>
  rbx 0x7ff779ed3490     140700879238288        r9  0x77f4b8           7861432                eflags 0x206              [ PF IF ]
* rcx 0x7ff779c5b000     140700876648448        r10 0x50083f3dfd39     87996350987577         cs     0x33               51
  rdx 0x77e360           7856992                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff779c5b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff779c5b000`. `rip` was `0x7ff779b41454` and is now `0x7ff779b4145b`. The instruction is 7 bytes long (`48 8d 0d a5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 21, line 52: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff779b4145b <main+11>:    call   0x7ff779b43720 <Open_Screen>
(gdb) nexti
[New Thread 4280.0x21c8]
[New Thread 4280.0x2af4]
[New Thread 4280.0x5f6c]
[New Thread 4280.0x30d0]
[Thread 4280.0x30d0 exited with code 0]
[New Thread 4280.0x38c4]
[New Thread 4280.0x2894]
[New Thread 4280.0x6248]
[New Thread 4280.0xb3c]
[Thread 4280.0xb3c exited with code 0]
[Thread 4280.0x38c4 exited with code 1]
[New Thread 4280.0x6664]
[New Thread 4280.0x334c]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff779b41460     <main.main_Next>
  rbx 0x7ff779ed3490     140700879238288      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff779ed35d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff779c5b000` and is now `0x3c`. `rdx` was `0x77e360` and is now `0x71c18690`. `r8` was `0x78eb20` and is now `0xe3830d20`. `r9` was `0x77f4b8` and is now `0xbeeb8da01859f727`. `r10` was `0x50083f3dfd39` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff779b4145b` and is now `0x7ff779b41460`. The instruction is 5 bytes long (`e8 c0 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 21, line 54: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff779b41460 <main.main_Next>:    call   0x7ff779b43745 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff779b41465     <main.main_Next+5>
  rbx 0x7ff779ed3490     140700879238288      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x3c` and is now `0x5ffdc0`. `rdx` was `0x71c18690` and is now `0x0`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x10000`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x246`. `rip` was `0x7ff779b41460` and is now `0x7ff779b41465`. The instruction is 5 bytes long (`e8 e0 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 21, line 55: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff779b41465 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff779b41467     <main.main_Next+7>
  rbx 0x7ff779ed3490     140700879238288        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff779b41465` and is now `0x7ff779b41467`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 21, line 56: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff779b41467 <main.main_Next+7>:    je     0x7ff779b41495 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff779b41469     <main.main_Next+9>
  rbx 0x7ff779ed3490     140700879238288        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff779b41467` and is now `0x7ff779b41469`. The instruction is 2 bytes long (`74 2c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 21, line 57: `lea rcx, [Hello]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff779b41469 <main.main_Next+9>:    lea    rcx,[rip+0x119b9a]        # 0x7ff779c5b00a <Hello>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff779b41470     <main.main_Next+16>
  rbx 0x7ff779ed3490     140700879238288        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x7ff779c5b00a     140700876648458        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff779c5b00a` goes into `rcx`. This is the address of `Hello`.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x7ff779c5b00a`. `rip` was `0x7ff779b41469` and is now `0x7ff779b41470`. The instruction is 7 bytes long (`48 8d 0d 9a 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 21, line 58: `mov edx, 190`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff779b41470 <main.main_Next+16>:    mov    edx,0xbe
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff779b41475     <main.main_Next+21>
  rbx 0x7ff779ed3490     140700879238288        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff779c5b00a     140700876648458        r10 0x0                0                      cs     0x33               51
* rdx 0xbe               190                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It puts the number 190 (in hex `0xbe`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xbe`. `rip` was `0x7ff779b41470` and is now `0x7ff779b41475`. The instruction is 5 bytes long (`ba be 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 21, line 59: `mov r8d, 190`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff779b41475 <main.main_Next+21>:    mov    r8d,0xbe
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0xbe               190                  * rip    0x7ff779b4147b     <main.main_Next+27>
  rbx 0x7ff779ed3490     140700879238288        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff779c5b00a     140700876648458        r10 0x0                0                      cs     0x33               51
  rdx 0xbe               190                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It puts the number 190 (in hex `0xbe`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xbe`. `rip` was `0x7ff779b41475` and is now `0x7ff779b4147b`. The instruction is 6 bytes long (`41 b8 be 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 21, line 60: `mov r9d, 24`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff779b4147b <main.main_Next+27>:    mov    r9d,0x18
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xbe               190                  * rip    0x7ff779b41481     <main.main_Next+33>
  rbx 0x7ff779ed3490     140700879238288      * r9  0x18               24                     eflags 0x202              [ IF ]
  rcx 0x7ff779c5b00a     140700876648458        r10 0x0                0                      cs     0x33               51
  rdx 0xbe               190                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It puts the number 24 (in hex `0x18`) into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x18`. `rip` was `0x7ff779b4147b` and is now `0x7ff779b41481`. The instruction is 6 bytes long (`41 b9 18 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 21, line 61: `mov dword [rsp+32], GREEN`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff779b41481 <main.main_Next+33>:    mov    DWORD PTR [rsp+0x20],0xff88ff39
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0xa0    0xfe    0x5f    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0xbe               190                  * rip    0x7ff779b41489     <main.main_Next+41>
  rbx 0x7ff779ed3490     140700879238288        r9  0x18               24                     eflags 0x202              [ IF ]
  rcx 0x7ff779c5b00a     140700876648458        r10 0x0                0                      cs     0x33               51
  rdx 0xbe               190                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/4xb 0x5ffe70
0x5ffe70:    0x39    0xff    0x88    0xff
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It puts the number `0xff88ff39` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0x5ffea0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff779b41481` and is now `0x7ff779b41489`. The instruction is 8 bytes long (`c7 44 24 20 39 ff 88 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `a0 fe 5f 00` and are now `39 ff 88 ff`. The lowest byte stands first. As a number that is `0xff88ff39` (with a sign that is -7798983).

#### Step 12 of 21, line 62: `call DrawText`

*draw the text*

```text
(gdb) x/i $rip
=> 0x7ff779b41489 <main.main_Next+41>:    call   0x7ff779c13a10 <DrawText>
(gdb) nexti
(gdb) info registers
* rax 0x440              1088                 * r8  0x96684b0          157713584            * rip    0x7ff779b4148e     <main.main_Next+46>
  rbx 0x7ff779ed3490     140700879238288      * r9  0x96684b0          157713584            * eflags 0x206              [ PF IF ]
* rcx 0xaa091b0          178295216            * r10 0x9719fe0          158441440              cs     0x33               51
* rdx 0x0                0                    * r11 0x41200000         1092616192             ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It calls a function that we did not write: `DrawText`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x440`. `rcx` was `0x7ff779c5b00a` and is now `0xaa091b0`. `rdx` was `0xbe` and is now `0x0`. `r8` was `0xbe` and is now `0x96684b0`. `r9` was `0x18` and is now `0x96684b0`. `r10` was `0x0` and is now `0x9719fe0`. `r11` was `0x246` and is now `0x41200000`. `rip` was `0x7ff779b41489` and is now `0x7ff779b4148e`. The instruction is 5 bytes long (`e8 82 25 0d 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 21, line 63: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff779b4148e <main.main_Next+46>:    call   0x7ff779b43784 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff779b41493     <main.main_Next+51>
  rbx 0x7ff779ed3490     140700879238288      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7bc370           8110960              * r10 0x7ffd1197a720     140724898604832        cs     0x33               51
  rdx 0x0                0                    * r11 0x31f800           3274752                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x440` and is now `0x1`. `rcx` was `0xaa091b0` and is now `0x7bc370`. `r8` was `0x96684b0` and is now `0x0`. `r9` was `0x96684b0` and is now `0x0`. `r10` was `0x9719fe0` and is now `0x7ffd1197a720`. `r11` was `0x41200000` and is now `0x31f800`. `rip` was `0x7ff779b4148e` and is now `0x7ff779b41493`. The instruction is 5 bytes long (`e8 f1 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 21, line 64: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff779b41493 <main.main_Next+51>:    jmp    0x7ff779b41460 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff779b41460     <main.main_Next>
  rbx 0x7ff779ed3490     140700879238288        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7bc370           8110960                r10 0x7ffd1197a720     140724898604832        cs     0x33               51
  rdx 0x0                0                      r11 0x31f800           3274752                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff779b41493` and is now `0x7ff779b41460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 21, line 54: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff779b41460 <main.main_Next>:    call   0x7ff779b43745 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff779b41465     <main.main_Next+5>
  rbx 0x7ff779ed3490     140700879238288        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x7bc370           8110960              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x31f800           3274752                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x7ffd1197a720` and is now `0x2`. `rip` was `0x7ff779b41460` and is now `0x7ff779b41465`. The instruction is 5 bytes long (`e8 e0 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 21, line 55: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff779b41465 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff779b41467     <main.main_Next+7>
  rbx 0x7ff779ed3490     140700879238288        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x7bc370           8110960                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x31f800           3274752                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff779b41465` and is now `0x7ff779b41467`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 21, line 56: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff779b41467 <main.main_Next+7>:    je     0x7ff779b41495 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff779b41495     <main.main_Close>
  rbx 0x7ff779ed3490     140700879238288        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7bc370           8110960                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x31f800           3274752                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff779b41467` and is now `0x7ff779b41495`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 21, line 66: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff779b41495 <main.main_Close>:    call   0x7ff779b43792 <Close_Screen>
(gdb) nexti
[Thread 4280.0x334c exited with code 0]
[Thread 4280.0x6664 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff779b4149a     <main.main_Pop_Regi…
  rbx 0x7ff779ed3490     140700879238288        r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff779c74aa3     140700876753571        cs     0x33               51
* rdx 0x7ff779c74aa3     140700876753571      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7bc370` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff779c74aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff779c74aa3`. `r11` was `0x31f800` and is now `0x246`. `rip` was `0x7ff779b41495` and is now `0x7ff779b4149a`. The instruction is 5 bytes long (`e8 f8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 21, line 68: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff779b4149a <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff779b4149c     <main.main_Pop_Regi…
  rbx 0x7ff779ed3490     140700879238288        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff779c74aa3     140700876753571        cs     0x33               51
  rdx 0x7ff779c74aa3     140700876753571        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff779ed3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000ff88ff39    0x00007ff779ed3490
0x5ffe80:    0x0000000000000001    0x00007ff779b410c9
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff779b4149a` and is now `0x7ff779b4149c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 21, line 69: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff779b4149c <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff779b414a0     <main.main_Pop_Regi…
  rbx 0x7ff779ed3490     140700879238288        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff779c74aa3     140700876753571        cs     0x33               51
  rdx 0x7ff779c74aa3     140700876753571        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff779b410c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff779c580c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff779b4149c` and is now `0x7ff779b414a0`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 21 of 21, line 70: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff779b414a0 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff779b410c9     <__tmainCRTStartup+…
  rbx 0x7ff779ed3490     140700879238288        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff779c74aa3     140700876753571        cs     0x33               51
  rdx 0x7ff779c74aa3     140700876753571        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x77e360           7856992                es     0x2b               43
  rbp 0x7ff779ed3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x77def0           7855856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff779c580c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/31xb 0x7ff779c5b000
0x7ff779c5b000 <__data_start__>:    0x4d    0x79    0x20    0x65    0x6e    0x67    0x69    0x6e
0x7ff779c5b008 <__data_start__+8>:    0x65    0x00    0x48    0x65    0x72    0x65    0x20    0x77
0x7ff779c5b010 <Hello+6>:    0x69    0x6c    0x6c    0x20    0x62    0x65    0x20    0x61
0x7ff779c5b018 <Hello+14>:    0x20    0x77    0x6f    0x72    0x6c    0x64    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff779b410c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff779b414a0` and is now `0x7ff779b410c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 b4 79 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [50-engine.pdf](../textbook/steps/50-engine.pdf) shows the steps of the other programs of this chapter, too: `bars` (62), `broken` (32), `clock` (43), `fixed` (34), `slow` (47).

[Back to Week 71](WEEK071.md)
