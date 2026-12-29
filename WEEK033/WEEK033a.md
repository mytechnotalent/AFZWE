# Week 33a: Every Line and Every Step in GDB

This is the second notebook of [Week 33](WEEK033.md), *The Stack: push and pop, Byte by Byte*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `watch.asm`: the source code

```nasm
;
; FILE: watch.asm
;
; DESCRIPTION:
; Watches rsp while numbers come and go.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "rsp moved by %lld, on top lies %lld", 10, 0        ; line for one step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows how far rsp has moved, and the number on top.
;
; @details It must subtract its own return address and its own space.
;
; @param   rbx  first rsp
; @retval  None
;
Show:
.Show_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.Show_Calculate:
  lea       rax, [rsp+48]                                       ; where rsp was before the call
  mov       rdx, rbx                                            ; load the first rsp
  sub       rdx, rax                                            ; subtract the new one
  mov       r8, [rax]                                           ; read what lies on top
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
.Show_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Pushes three numbers and takes them off again.
;
; @details rbx keeps the first rsp. r12 is saved only to have 16 bytes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       rbx, rsp                                            ; remember where rsp is now
.main_Push:
  push      11                                                  ; first number
  push      22                                                  ; second number
  call      Show                                                ; show the top
  push      33                                                  ; third number
  push      44                                                  ; fourth number
  call      Show                                                ; show the top
.main_Pop:
  pop       rax                                                 ; take 44 off
  pop       rax                                                 ; take 33 off
  call      Show                                                ; show the top
  pop       rax                                                 ; take 22 off
  pop       rax                                                 ; take 11 off
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                          | **What it does**                                             |
| -------- | ------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                     | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                                   | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                     | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                   | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                                           | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "rsp moved by %lld, on top lies %lld", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                                   | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `Show:`                                           | The function `Show` begins here. What it does: Shows how far rsp has moved, and the number on top. |
| 41       | `.Show_Push_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Push_Registers`. |
| 42       | `sub rsp, 40`                                     | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 43       | `.Show_Calculate:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Calculate`. |
| 44       | `lea rax, [rsp+48]`                               | It works out the address in `rsp` plus 48 and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 45       | `mov rdx, rbx`                                    | It copies the number in `rbx` into `rdx`. `rbx` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 46       | `sub rdx, rax`                                    | It subtracts the number in `rax` from `rdx` (8 bytes). The difference stays in `rdx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 47       | `mov r8, [rax]`                                   | It goes to the memory at the address in `rax`, reads 8 bytes and copies them into `r8`. The memory keeps its number. The old number in `r8` is gone. No flag changes. |
| 48       | `lea rcx, [Text]`                                 | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 49       | `call printf`                                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 50       | `.Show_Pop_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Pop_Registers`. |
| 51       | `add rsp, 40`                                     | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 52       | `ret`                                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 62       | `main:`                                           | The function `main` begins here. What it does: Pushes three numbers and takes them off again. |
| 63       | `.main_Push_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 64       | `push rbx`                                        | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 65       | `mov rbx, rsp`                                    | It copies the number in `rsp` into `rbx`. `rsp` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 66       | `.main_Push:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push`. |
| 67       | `push 11`                                         | It puts the number 11 on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 68       | `push 22`                                         | It puts the number 22 on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 69       | `call Show`                                       | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows how far rsp has moved, and the number on top. |
| 70       | `push 33`                                         | It puts the number 33 on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 71       | `push 44`                                         | It puts the number 44 on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 72       | `call Show`                                       | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows how far rsp has moved, and the number on top. |
| 73       | `.main_Pop:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop`. |
| 74       | `pop rax`                                         | It takes the top number from the stack and puts it into `rax`, then `rsp` becomes 8 larger. No flag changes. |
| 75       | `pop rax`                                         | It takes the top number from the stack and puts it into `rax`, then `rsp` becomes 8 larger. No flag changes. |
| 76       | `call Show`                                       | It calls the function `Show`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show`. When `Show` is done, its `ret` comes back to the next line. What `Show` does: Shows how far rsp has moved, and the number on top. |
| 77       | `pop rax`                                         | It takes the top number from the stack and puts it into `rax`, then `rsp` becomes 8 larger. No flag changes. |
| 78       | `pop rax`                                         | It takes the top number from the stack and puts it into `rax`, then `rsp` becomes 8 larger. No flag changes. |
| 79       | `.main_Pop_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 80       | `xor eax, eax`                                    | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 81       | `pop rbx`                                         | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 82       | `ret`                                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `watch` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK033
PS> nasm -f win64 watch.asm
PS> gcc watch.obj -o watch.exe
PS> gdb -q .\watch.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7d7fc1473 in main ()
(gdb) x/i $rip
=> 0x7ff7d7fc1473 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 33 watch
```

#### Step 1 of 43, line 64: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1473 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7fc7170     140702457295216        r8  0x7371a0           7565728              * rip    0x7ff7d7fc1474     <main+1>
  rbx 0x7ff7d7fc7040     140702457294912        r9  0x733698           7550616                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9cd4f6caafea     172438487478250        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d7fc7040    0x00007ff7d7fc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d7fc14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7d7fc7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7d7fc1473` and is now `0x7ff7d7fc1474`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 fc d7 f7 7f 00 00`. As a number that is `0x7ff7d7fc7040`.

#### Step 2 of 43, line 65: `mov rbx, rsp`

*remember where rsp is now*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1474 <main+1>:    mov    rbx,rsp
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7fc7170     140702457295216        r8  0x7371a0           7565728              * rip    0x7ff7d7fc1477     <main.main_Push>
* rbx 0x5ffe80           6291072                r9  0x733698           7550616                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9cd4f6caafea     172438487478250        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d7fc7040    0x00007ff7d7fc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d7fc14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rbx`. The number is 6291072 (in hex `0x5ffe80`). Before, `rbx` held `0x7ff7d7fc7040`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff7d7fc7040` and is now `0x5ffe80`. `rip` was `0x7ff7d7fc1474` and is now `0x7ff7d7fc1477`. The instruction is 3 bytes long (`48 89 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 43, line 67: `push 11`

*first number*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1477 <main.main_Push>:    push   0xb
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7fc7170     140702457295216        r8  0x7371a0           7565728              * rip    0x7ff7d7fc1479     <main.main_Push+2>
  rbx 0x5ffe80           6291072                r9  0x733698           7550616                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9cd4f6caafea     172438487478250        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x000000000000000b    0x00007ff7d7fc7040
0x5ffe88:    0x00007ff7d7fc10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d7fc14a0    0x00000000005ffedc
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number 11 (in hex `0xb`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7d7fc1477` and is now `0x7ff7d7fc1479`. The instruction is 2 bytes long (`6a 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `0b 00 00 00 00 00 00 00`. As a number that is 11 (in hex `0xb`).

#### Step 4 of 43, line 68: `push 22`

*second number*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1479 <main.main_Push+2>:    push   0x16
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7fc7170     140702457295216        r8  0x7371a0           7565728              * rip    0x7ff7d7fc147b     <main.main_Push+4>
  rbx 0x5ffe80           6291072                r9  0x733698           7550616                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9cd4f6caafea     172438487478250        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x0000000000000016    0x000000000000000b
0x5ffe80:    0x00007ff7d7fc7040    0x00007ff7d7fc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d7fc14a0
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 22 (in hex `0x16`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff7d7fc1479` and is now `0x7ff7d7fc147b`. The instruction is 2 bytes long (`6a 16`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `16 00 00 00 00 00 00 00`. As a number that is 22 (in hex `0x16`).

#### Step 5 of 43, line 69: `call Show`

*show the top*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc147b <main.main_Push+4>:    call   0x7ff7d7fc1450 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7fc7170     140702457295216        r8  0x7371a0           7565728              * rip    0x7ff7d7fc1450     <Show.Show_Push_Reg…
  rbx 0x5ffe80           6291072                r9  0x733698           7550616                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9cd4f6caafea     172438487478250        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe68           0x5ffe68               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe68:    0x00007ff7d7fc1480    0x0000000000000016
0x5ffe78:    0x000000000000000b    0x00007ff7d7fc7040
0x5ffe88:    0x00007ff7d7fc10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7d7fc1480`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe68`. `rip` was `0x7ff7d7fc147b` and is now `0x7ff7d7fc1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe68`, holds `80 14 fc d7 f7 7f 00 00`. As a number that is `0x7ff7d7fc1480`.

#### Step 6 of 43, line 42: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1450 <Show.Show_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d7fc7170     140702457295216        r8  0x7371a0           7565728              * rip    0x7ff7d7fc1454     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x733698           7550616              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x9cd4f6caafea     172438487478250        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d7fc7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7d7fc1480
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291048 (in hex `0x5ffe68`). The processor calculates 6291048 − 40 = 6291008 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe68` and is now `0x5ffe40`. `rip` was `0x7ff7d7fc1450` and is now `0x7ff7d7fc1454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 7 of 43, line 44: `lea rax, [rsp+48]`

*where rsp was before the call*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1454 <Show.Show_Calculate>:    lea    rax,[rsp+0x30]
(gdb) stepi
(gdb) info registers
* rax 0x5ffe70           6291056                r8  0x7371a0           7565728              * rip    0x7ff7d7fc1459     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x733698           7550616                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x9cd4f6caafea     172438487478250        cs     0x33               51
  rdx 0x72ded0           7528144                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d7fc7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7d7fc1480
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rsp` holds 6291008 (in hex `0x5ffe40`). The result 6291056 (in hex `0x5ffe70`) goes into `rax`.
- **Registers:**  `rax` was `0x7ff7d7fc7170` and is now `0x5ffe70`. `rip` was `0x7ff7d7fc1454` and is now `0x7ff7d7fc1459`. The instruction is 5 bytes long (`48 8d 44 24 30`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 43, line 45: `mov rdx, rbx`

*load the first rsp*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1459 <Show.Show_Calculate+5>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x5ffe70           6291056                r8  0x7371a0           7565728              * rip    0x7ff7d7fc145c     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x733698           7550616                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x9cd4f6caafea     172438487478250        cs     0x33               51
* rdx 0x5ffe80           6291072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d7fc7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7d7fc1480
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is 6291072 (in hex `0x5ffe80`). Before, `rdx` held `0x72ded0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x72ded0` and is now `0x5ffe80`. `rip` was `0x7ff7d7fc1459` and is now `0x7ff7d7fc145c`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 43, line 46: `sub rdx, rax`

*subtract the new one*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc145c <Show.Show_Calculate+8>:    sub    rdx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5ffe70           6291056                r8  0x7371a0           7565728              * rip    0x7ff7d7fc145f     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x733698           7550616                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x9cd4f6caafea     172438487478250        cs     0x33               51
* rdx 0x10               16                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d7fc7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7d7fc1480
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rdx` held 6291072 (in hex `0x5ffe80`). `rax` holds 6291056 (in hex `0x5ffe70`). The processor calculates 6291072 − 6291056 = 16 and puts the result into `rdx`.
- **Registers:**  `rdx` was `0x5ffe80` and is now `0x10`. `rip` was `0x7ff7d7fc145c` and is now `0x7ff7d7fc145f`. The instruction is 3 bytes long (`48 29 c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 43, line 47: `mov r8, [rax]`

*read what lies on top*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc145f <Show.Show_Calculate+11>:    mov    r8,QWORD PTR [rax]
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x16    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5ffe70           6291056              * r8  0x16               22                   * rip    0x7ff7d7fc1462     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x733698           7550616                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x9cd4f6caafea     172438487478250        cs     0x33               51
  rdx 0x10               16                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d7fc7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7d7fc1480
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x16    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds 6291056 (in hex `0x5ffe70`). That is the address: `0x5ffe70`. It copies 8 bytes from the memory at `[rax]` into `r8`. The number is 22 (in hex `0x16`). Before, `r8` held `0x7371a0`. That old number is gone now. The memory at `[rax]` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7371a0` and is now `0x16`. `rip` was `0x7ff7d7fc145f` and is now `0x7ff7d7fc1462`. The instruction is 3 bytes long (`4c 8b 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe70`: `16 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 22 (in hex `0x16`).

#### Step 11 of 43, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1462 <Show.Show_Calculate+14>:    lea    rcx,[rip+0x1b97]        # 0x7ff7d7fc3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x5ffe70           6291056                r8  0x16               22                   * rip    0x7ff7d7fc1469     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x733698           7550616                eflags 0x202              [ IF ]
* rcx 0x7ff7d7fc3000     140702457278464        r10 0x9cd4f6caafea     172438487478250        cs     0x33               51
  rdx 0x10               16                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7d7fc7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7d7fc1480
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d7fc3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7d7fc3000`. `rip` was `0x7ff7d7fc1462` and is now `0x7ff7d7fc1469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 43, line 49: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1469 <Show.Show_Calculate+21>:    call   0x7ff7d7fc25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc146e     <Show.Show_Pop_Regi…
  rbx 0x5ffe80           6291072              * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffd90           6290832              * r10 0x5ffa5e           6290014                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000010
0x5ffe50:    0x0000000000000016    0x0000000000733698
0x5ffe60:    0x00007ffd15fe9e20    0x00007ff7d7fc1480
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5ffe70` and is now `0x20`. `rcx` was `0x7ff7d7fc3000` and is now `0x5ffd90`. `rdx` was `0x10` and is now `0x10000`. `r8` was `0x16` and is now `0x7ffffffffffffffc`. `r9` was `0x733698` and is now `0x2042`. `r10` was `0x9cd4f6caafea` and is now `0x5ffa5e`. `r11` was `0x5ffe88` and is now `0x5ffc90`. `rip` was `0x7ff7d7fc1469` and is now `0x7ff7d7fc146e`. The instruction is 5 bytes long (`e8 72 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 43, line 51: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc146e <Show.Show_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1472     <Show.Show_Pop_Regi…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe68           0x5ffe68               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe68:    0x00007ff7d7fc1480    0x0000000000000016
0x5ffe78:    0x000000000000000b    0x00007ff7d7fc7040
0x5ffe88:    0x00007ff7d7fc10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 + 40 = 6291048 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe68`. `rip` was `0x7ff7d7fc146e` and is now `0x7ff7d7fc1472`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 14 of 43, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1472 <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1480     <main.main_Push+9>
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x0000000000000016    0x000000000000000b
0x5ffe80:    0x00007ff7d7fc7040    0x00007ff7d7fc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d7fc14a0
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d7fc1480`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe68` and is now `0x5ffe70`. `rip` was `0x7ff7d7fc1472` and is now `0x7ff7d7fc1480`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe68`. There stood `80 14 fc d7 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 15 of 43, line 70: `push 33`

*third number*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1480 <main.main_Push+9>:    push   0x21
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1482     <main.main_Push+11>
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe68           0x5ffe68               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe68:    0x0000000000000021    0x0000000000000016
0x5ffe78:    0x000000000000000b    0x00007ff7d7fc7040
0x5ffe88:    0x00007ff7d7fc10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe70` becomes `0x5ffe68`. Then the number 33 (in hex `0x21`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe68`. `rip` was `0x7ff7d7fc1480` and is now `0x7ff7d7fc1482`. The instruction is 2 bytes long (`6a 21`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe68`, holds `21 00 00 00 00 00 00 00`. As a number that is 33 (in hex `0x21`).

#### Step 16 of 43, line 71: `push 44`

*fourth number*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1482 <main.main_Push+11>:    push   0x2c
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1484     <main.main_Push+13>
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x000000000000002c    0x0000000000000021
0x5ffe70:    0x0000000000000016    0x000000000000000b
0x5ffe80:    0x00007ff7d7fc7040    0x00007ff7d7fc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe68` becomes `0x5ffe60`. Then the number 44 (in hex `0x2c`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe68` and is now `0x5ffe60`. `rip` was `0x7ff7d7fc1482` and is now `0x7ff7d7fc1484`. The instruction is 2 bytes long (`6a 2c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe60`, holds `2c 00 00 00 00 00 00 00`. As a number that is 44 (in hex `0x2c`).

#### Step 17 of 43, line 72: `call Show`

*show the top*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1484 <main.main_Push+13>:    call   0x7ff7d7fc1450 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1450     <Show.Show_Push_Reg…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7d7fc1489    0x000000000000002c
0x5ffe68:    0x0000000000000021    0x0000000000000016
0x5ffe78:    0x000000000000000b    0x00007ff7d7fc7040
0x5ffe88:    0x00007ff7d7fc10c9    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7d7fc1489`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7d7fc1484` and is now `0x7ff7d7fc1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `89 14 fc d7 f7 7f 00 00`. As a number that is `0x7ff7d7fc1489`.

#### Step 18 of 43, line 42: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1450 <Show.Show_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1454     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000003e    0x00007ff7d7fc146e
0x5ffe40:    0x000000000000003e    0x0000000000000010
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x0000000000000021
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291032 (in hex `0x5ffe58`). The processor calculates 6291032 − 40 = 6290992 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe30`. `rip` was `0x7ff7d7fc1450` and is now `0x7ff7d7fc1454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 19 of 43, line 44: `lea rax, [rsp+48]`

*where rsp was before the call*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1454 <Show.Show_Calculate>:    lea    rax,[rsp+0x30]
(gdb) stepi
(gdb) info registers
* rax 0x5ffe60           6291040                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1459     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000003e    0x00007ff7d7fc146e
0x5ffe40:    0x000000000000003e    0x0000000000000010
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x0000000000000021
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rsp` holds 6290992 (in hex `0x5ffe30`). The result 6291040 (in hex `0x5ffe60`) goes into `rax`.
- **Registers:**  `rax` was `0x20` and is now `0x5ffe60`. `rip` was `0x7ff7d7fc1454` and is now `0x7ff7d7fc1459`. The instruction is 5 bytes long (`48 8d 44 24 30`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 43, line 45: `mov rdx, rbx`

*load the first rsp*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1459 <Show.Show_Calculate+5>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x5ffe60           6291040                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc145c     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
* rdx 0x5ffe80           6291072                r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000003e    0x00007ff7d7fc146e
0x5ffe40:    0x000000000000003e    0x0000000000000010
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x0000000000000021
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is 6291072 (in hex `0x5ffe80`). Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x5ffe80`. `rip` was `0x7ff7d7fc1459` and is now `0x7ff7d7fc145c`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 43, line 46: `sub rdx, rax`

*subtract the new one*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc145c <Show.Show_Calculate+8>:    sub    rdx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5ffe60           6291040                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc145f     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
* rdx 0x20               32                     r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000003e    0x00007ff7d7fc146e
0x5ffe40:    0x000000000000003e    0x0000000000000010
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x0000000000000021
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rdx` held 6291072 (in hex `0x5ffe80`). `rax` holds 6291040 (in hex `0x5ffe60`). The processor calculates 6291072 − 6291040 = 32 and puts the result into `rdx`.
- **Registers:**  `rdx` was `0x5ffe80` and is now `0x20`. `rip` was `0x7ff7d7fc145c` and is now `0x7ff7d7fc145f`. The instruction is 3 bytes long (`48 29 c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 43, line 47: `mov r8, [rax]`

*read what lies on top*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc145f <Show.Show_Calculate+11>:    mov    r8,QWORD PTR [rax]
(gdb) x/8xb 0x5ffe60
0x5ffe60:    0x2c    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5ffe60           6291040              * r8  0x2c               44                   * rip    0x7ff7d7fc1462     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x20               32                     r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000003e    0x00007ff7d7fc146e
0x5ffe40:    0x000000000000003e    0x0000000000000010
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x0000000000000021
(gdb) x/8xb 0x5ffe60
0x5ffe60:    0x2c    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds 6291040 (in hex `0x5ffe60`). That is the address: `0x5ffe60`. It copies 8 bytes from the memory at `[rax]` into `r8`. The number is 44 (in hex `0x2c`). Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. The memory at `[rax]` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2c`. `rip` was `0x7ff7d7fc145f` and is now `0x7ff7d7fc1462`. The instruction is 3 bytes long (`4c 8b 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe60`: `2c 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 44 (in hex `0x2c`).

#### Step 23 of 43, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1462 <Show.Show_Calculate+14>:    lea    rcx,[rip+0x1b97]        # 0x7ff7d7fc3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x5ffe60           6291040                r8  0x2c               44                   * rip    0x7ff7d7fc1469     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7d7fc3000     140702457278464        r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x20               32                     r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000003e    0x00007ff7d7fc146e
0x5ffe40:    0x000000000000003e    0x0000000000000010
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x0000000000000021
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d7fc3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffd90` and is now `0x7ff7d7fc3000`. `rip` was `0x7ff7d7fc1462` and is now `0x7ff7d7fc1469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 43, line 49: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1469 <Show.Show_Calculate+21>:    call   0x7ff7d7fc25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc146e     <Show.Show_Pop_Regi…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816              * r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x000000000000003e    0x0000000000000020
0x5ffe40:    0x000000000000002c    0x0000000000002042
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x0000000000000021
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5ffe60` and is now `0x20`. `rcx` was `0x7ff7d7fc3000` and is now `0x5ffd80`. `rdx` was `0x20` and is now `0x10000`. `r8` was `0x2c` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa5e` and is now `0x5ffa4e`. `r11` was `0x5ffc90` and is now `0x5ffc80`. `rip` was `0x7ff7d7fc1469` and is now `0x7ff7d7fc146e`. The instruction is 5 bytes long (`e8 72 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 43, line 51: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc146e <Show.Show_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1472     <Show.Show_Pop_Regi…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7d7fc1489    0x000000000000002c
0x5ffe68:    0x0000000000000021    0x0000000000000016
0x5ffe78:    0x000000000000000b    0x00007ff7d7fc7040
0x5ffe88:    0x00007ff7d7fc10c9    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 40 = 6291032 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe58`. `rip` was `0x7ff7d7fc146e` and is now `0x7ff7d7fc1472`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 26 of 43, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1472 <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1489     <main.main_Pop>
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x000000000000002c    0x0000000000000021
0x5ffe70:    0x0000000000000016    0x000000000000000b
0x5ffe80:    0x00007ff7d7fc7040    0x00007ff7d7fc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d7fc1489`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7d7fc1472` and is now `0x7ff7d7fc1489`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `89 14 fc d7 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 27 of 43, line 74: `pop rax`

*take 44 off*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1489 <main.main_Pop>:    pop    rax
(gdb) stepi
(gdb) info registers
* rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc148a     <main.main_Pop+1>
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe68           0x5ffe68               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe68:    0x0000000000000021    0x0000000000000016
0x5ffe78:    0x000000000000000b    0x00007ff7d7fc7040
0x5ffe88:    0x00007ff7d7fc10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rax`: 44 (in hex `0x2c`). Then `rsp` becomes 8 larger: `0x5ffe60` becomes `0x5ffe68`.
- **Registers:**  `rax` was `0x20` and is now `0x2c`. `rsp` was `0x5ffe60` and is now `0x5ffe68`. `rip` was `0x7ff7d7fc1489` and is now `0x7ff7d7fc148a`. The instruction is 1 byte long (`58`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe60`. There stood `2c 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 28 of 43, line 75: `pop rax`

*take 33 off*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc148a <main.main_Pop+1>:    pop    rax
(gdb) stepi
(gdb) info registers
* rax 0x21               33                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc148b     <main.main_Pop+2>
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x0000000000000016    0x000000000000000b
0x5ffe80:    0x00007ff7d7fc7040    0x00007ff7d7fc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d7fc14a0
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rax`: 33 (in hex `0x21`). Then `rsp` becomes 8 larger: `0x5ffe68` becomes `0x5ffe70`.
- **Registers:**  `rax` was `0x2c` and is now `0x21`. `rsp` was `0x5ffe68` and is now `0x5ffe70`. `rip` was `0x7ff7d7fc148a` and is now `0x7ff7d7fc148b`. The instruction is 1 byte long (`58`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe68`. There stood `21 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 29 of 43, line 76: `call Show`

*show the top*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc148b <main.main_Pop+2>:    call   0x7ff7d7fc1450 <Show.Show_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x21               33                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1450     <Show.Show_Push_Reg…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe68           0x5ffe68               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe68:    0x00007ff7d7fc1490    0x0000000000000016
0x5ffe78:    0x000000000000000b    0x00007ff7d7fc7040
0x5ffe88:    0x00007ff7d7fc10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7d7fc1490`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe68`. `rip` was `0x7ff7d7fc148b` and is now `0x7ff7d7fc1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe68`, holds `90 14 fc d7 f7 7f 00 00`. As a number that is `0x7ff7d7fc1490`.

#### Step 30 of 43, line 42: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1450 <Show.Show_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x21               33                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1454     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002c    0x0000000000002042
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x00007ff7d7fc1490
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291048 (in hex `0x5ffe68`). The processor calculates 6291048 − 40 = 6291008 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe68` and is now `0x5ffe40`. `rip` was `0x7ff7d7fc1450` and is now `0x7ff7d7fc1454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 31 of 43, line 44: `lea rax, [rsp+48]`

*where rsp was before the call*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1454 <Show.Show_Calculate>:    lea    rax,[rsp+0x30]
(gdb) stepi
(gdb) info registers
* rax 0x5ffe70           6291056                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1459     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002c    0x0000000000002042
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x00007ff7d7fc1490
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rsp` holds 6291008 (in hex `0x5ffe40`). The result 6291056 (in hex `0x5ffe70`) goes into `rax`.
- **Registers:**  `rax` was `0x21` and is now `0x5ffe70`. `rip` was `0x7ff7d7fc1454` and is now `0x7ff7d7fc1459`. The instruction is 5 bytes long (`48 8d 44 24 30`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 43, line 45: `mov rdx, rbx`

*load the first rsp*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1459 <Show.Show_Calculate+5>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x5ffe70           6291056                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc145c     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x5ffe80           6291072                r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002c    0x0000000000002042
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x00007ff7d7fc1490
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is 6291072 (in hex `0x5ffe80`). Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x5ffe80`. `rip` was `0x7ff7d7fc1459` and is now `0x7ff7d7fc145c`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 43, line 46: `sub rdx, rax`

*subtract the new one*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc145c <Show.Show_Calculate+8>:    sub    rdx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5ffe70           6291056                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc145f     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
* rdx 0x10               16                     r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002c    0x0000000000002042
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x00007ff7d7fc1490
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rdx` held 6291072 (in hex `0x5ffe80`). `rax` holds 6291056 (in hex `0x5ffe70`). The processor calculates 6291072 − 6291056 = 16 and puts the result into `rdx`.
- **Registers:**  `rdx` was `0x5ffe80` and is now `0x10`. `rip` was `0x7ff7d7fc145c` and is now `0x7ff7d7fc145f`. The instruction is 3 bytes long (`48 29 c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 43, line 47: `mov r8, [rax]`

*read what lies on top*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc145f <Show.Show_Calculate+11>:    mov    r8,QWORD PTR [rax]
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x16    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5ffe70           6291056              * r8  0x16               22                   * rip    0x7ff7d7fc1462     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd80           6290816                r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10               16                     r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002c    0x0000000000002042
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x00007ff7d7fc1490
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x16    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds 6291056 (in hex `0x5ffe70`). That is the address: `0x5ffe70`. It copies 8 bytes from the memory at `[rax]` into `r8`. The number is 22 (in hex `0x16`). Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. The memory at `[rax]` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x16`. `rip` was `0x7ff7d7fc145f` and is now `0x7ff7d7fc1462`. The instruction is 3 bytes long (`4c 8b 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe70`: `16 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 22 (in hex `0x16`).

#### Step 35 of 43, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1462 <Show.Show_Calculate+14>:    lea    rcx,[rip+0x1b97]        # 0x7ff7d7fc3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x5ffe70           6291056                r8  0x16               22                   * rip    0x7ff7d7fc1469     <Show.Show_Calculat…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7d7fc3000     140702457278464        r10 0x5ffa4e           6289998                cs     0x33               51
  rdx 0x10               16                     r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002c    0x0000000000002042
0x5ffe50:    0x0000000000000016    0x00007ff7d7fc1489
0x5ffe60:    0x000000000000002c    0x00007ff7d7fc1490
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d7fc3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffd80` and is now `0x7ff7d7fc3000`. `rip` was `0x7ff7d7fc1462` and is now `0x7ff7d7fc1469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 43, line 49: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1469 <Show.Show_Calculate+21>:    call   0x7ff7d7fc25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc146e     <Show.Show_Pop_Regi…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffd90           6290832              * r10 0x5ffa5e           6290014                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002c    0x0000000000000010
0x5ffe50:    0x0000000000000016    0x0000000000002042
0x5ffe60:    0x000000000000002c    0x00007ff7d7fc1490
0x5ffe70:    0x0000000000000016    0x000000000000000b
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5ffe70` and is now `0x20`. `rcx` was `0x7ff7d7fc3000` and is now `0x5ffd90`. `rdx` was `0x10` and is now `0x10000`. `r8` was `0x16` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa4e` and is now `0x5ffa5e`. `r11` was `0x5ffc80` and is now `0x5ffc90`. `rip` was `0x7ff7d7fc1469` and is now `0x7ff7d7fc146e`. The instruction is 5 bytes long (`e8 72 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 43, line 51: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc146e <Show.Show_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1472     <Show.Show_Pop_Regi…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe68           0x5ffe68               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe68:    0x00007ff7d7fc1490    0x0000000000000016
0x5ffe78:    0x000000000000000b    0x00007ff7d7fc7040
0x5ffe88:    0x00007ff7d7fc10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 + 40 = 6291048 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe68`. `rip` was `0x7ff7d7fc146e` and is now `0x7ff7d7fc1472`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 38 of 43, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1472 <Show.Show_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1490     <main.main_Pop+7>
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x0000000000000016    0x000000000000000b
0x5ffe80:    0x00007ff7d7fc7040    0x00007ff7d7fc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d7fc14a0
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d7fc1490`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe68` and is now `0x5ffe70`. `rip` was `0x7ff7d7fc1472` and is now `0x7ff7d7fc1490`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe68`. There stood `90 14 fc d7 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 39 of 43, line 77: `pop rax`

*take 22 off*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1490 <main.main_Pop+7>:    pop    rax
(gdb) stepi
(gdb) info registers
* rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1491     <main.main_Pop+8>
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x000000000000000b    0x00007ff7d7fc7040
0x5ffe88:    0x00007ff7d7fc10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d7fc14a0    0x00000000005ffedc
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rax`: 22 (in hex `0x16`). Then `rsp` becomes 8 larger: `0x5ffe70` becomes `0x5ffe78`.
- **Registers:**  `rax` was `0x20` and is now `0x16`. `rsp` was `0x5ffe70` and is now `0x5ffe78`. `rip` was `0x7ff7d7fc1490` and is now `0x7ff7d7fc1491`. The instruction is 1 byte long (`58`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe70`. There stood `16 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 40 of 43, line 78: `pop rax`

*take 11 off*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1491 <main.main_Pop+8>:    pop    rax
(gdb) stepi
(gdb) info registers
* rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1492     <main.main_Pop_Regi…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d7fc7040    0x00007ff7d7fc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d7fc14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rax`: 11 (in hex `0xb`). Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rax` was `0x16` and is now `0xb`. `rsp` was `0x5ffe78` and is now `0x5ffe80`. `rip` was `0x7ff7d7fc1491` and is now `0x7ff7d7fc1492`. The instruction is 1 byte long (`58`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `0b 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 41 of 43, line 80: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1492 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1494     <main.main_Pop_Regi…
  rbx 0x5ffe80           6291072                r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d7fc7040    0x00007ff7d7fc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d7fc14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x7ff7d7fc1492` and is now `0x7ff7d7fc1494`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 43, line 81: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1494 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc1495     <main.main_Pop_Regi…
* rbx 0x7ff7d7fc7040     140702457294912        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7d7fc10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d7fc14a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7d7fc7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x5ffe80` and is now `0x7ff7d7fc7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7d7fc1494` and is now `0x7ff7d7fc1495`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 fc d7 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 43 of 43, line 82: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7d7fc1495 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d7fc10c9     <__tmainCRTStartup+…
  rbx 0x7ff7d7fc7040     140702457294912        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5e           6290014                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x72ded0           7528144                es     0x2b               43
  rbp 0x7ff7d7fc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d7fc14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/37xb 0x7ff7d7fc3000
0x7ff7d7fc3000 <__data_start__>:    0x72    0x73    0x70    0x20    0x6d    0x6f    0x76    0x65
0x7ff7d7fc3008 <__data_start__+8>:    0x64    0x20    0x62    0x79    0x20    0x25    0x6c    0x6c
0x7ff7d7fc3010 <__data_start__+16>:    0x64    0x2c    0x20    0x6f    0x6e    0x20    0x74    0x6f
0x7ff7d7fc3018 <__data_start__+24>:    0x70    0x20    0x6c    0x69    0x65    0x73    0x20    0x25
0x7ff7d7fc3020 <__data_start__+32>:    0x6c    0x6c    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d7fc10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7d7fc1495` and is now `0x7ff7d7fc10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 fc d7 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `gaps.asm`: the source code

```nasm
;
; FILE: gaps.asm
;
; DESCRIPTION:
; Exercise: this program has gaps in the book.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps a number safe on the stack.
;
; @details The calculation needs eax, but its number is needed later.
;
; @param   None
; @retval  eax  the number 50
;
main:
.main_Start:
  mov       eax, 8                                              ; load a number
  push      rax                                                 ; keep it safe
  mov       eax, 6                                              ; load another number
  imul      eax, eax, 7                                         ; calculate with it
  pop       rcx                                                 ; get the first number back
  add       eax, ecx                                            ; add it
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**           | **What it does**                                             |
| -------- | ------------------ | ------------------------------------------------------------ |
| 12       | `global main`      | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`    | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`            | The function `main` begins here. What it does: Keeps a number safe on the stack. |
| 29       | `.main_Start:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `mov eax, 8`       | It puts the number 8 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `push rax`         | It puts the number in `rax` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 32       | `mov eax, 6`       | It puts the number 6 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 33       | `imul eax, eax, 7` | It multiplies the number in `eax` by 7 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 34       | `pop rcx`          | It takes the top number from the stack and puts it into `rcx`, then `rsp` becomes 8 larger. No flag changes. |
| 35       | `add eax, ecx`     | It adds the number in `ecx` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 36       | `ret`              | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `gaps` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK033
PS> nasm -f win64 gaps.asm
PS> gcc gaps.obj -o gaps.exe
PS> gdb -q .\gaps.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7609a1450 in main ()
(gdb) x/i $rip
=> 0x7ff7609a1450 <main>:    mov    eax,0x8
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 33 gaps
```

#### Step 1 of 7, line 30: `mov eax, 8`

*load a number*

```text
(gdb) x/i $rip
=> 0x7ff7609a1450 <main>:    mov    eax,0x8
(gdb) stepi
(gdb) info registers
* rax 0x8                8                      r8  0x7a7160           8024416              * rip    0x7ff7609a1455     <main+5>
  rbx 0x7ff7609a7040     140700454383680        r9  0x7a3628           8009256                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x914bebe19254     159755266003540        cs     0x33               51
  rdx 0x79dea0           7986848                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79dea0           7986848                es     0x2b               43
  rbp 0x7ff7609a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x79de20           7986720                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7609a10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7609a1470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number `8` into `eax`. That fills 4 bytes. Before, `eax` held `0x609a7170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7609a7170` and is now `0x8`. `rip` was `0x7ff7609a1450` and is now `0x7ff7609a1455`. The instruction is 5 bytes long (`b8 08 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 7, line 31: `push rax`

*keep it safe*

```text
(gdb) x/i $rip
=> 0x7ff7609a1455 <main+5>:    push   rax
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7a7160           8024416              * rip    0x7ff7609a1456     <main+6>
  rbx 0x7ff7609a7040     140700454383680        r9  0x7a3628           8009256                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x914bebe19254     159755266003540        cs     0x33               51
  rdx 0x79dea0           7986848                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79dea0           7986848                es     0x2b               43
  rbp 0x7ff7609a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x79de20           7986720                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x0000000000000008    0x00007ff7609a10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7609a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7609a1455` and is now `0x7ff7609a1456`. The instruction is 1 byte long (`50`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `08 00 00 00 00 00 00 00`. As a number that is `8`.

#### Step 3 of 7, line 32: `mov eax, 6`

*load another number*

```text
(gdb) x/i $rip
=> 0x7ff7609a1456 <main+6>:    mov    eax,0x6
(gdb) stepi
(gdb) info registers
* rax 0x6                6                      r8  0x7a7160           8024416              * rip    0x7ff7609a145b     <main+11>
  rbx 0x7ff7609a7040     140700454383680        r9  0x7a3628           8009256                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x914bebe19254     159755266003540        cs     0x33               51
  rdx 0x79dea0           7986848                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79dea0           7986848                es     0x2b               43
  rbp 0x7ff7609a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x79de20           7986720                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x0000000000000008    0x00007ff7609a10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7609a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It puts the number `6` into `eax`. That fills 4 bytes. Before, `eax` held `8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x8` and is now `0x6`. `rip` was `0x7ff7609a1456` and is now `0x7ff7609a145b`. The instruction is 5 bytes long (`b8 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 7, line 33: `imul eax, eax, 7`

*calculate with it*

```text
(gdb) x/i $rip
=> 0x7ff7609a145b <main+11>:    imul   eax,eax,0x7
(gdb) stepi
(gdb) info registers
* rax 0x2a               42                     r8  0x7a7160           8024416              * rip    0x7ff7609a145e     <main+14>
  rbx 0x7ff7609a7040     140700454383680        r9  0x7a3628           8009256              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x914bebe19254     159755266003540        cs     0x33               51
  rdx 0x79dea0           7986848                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79dea0           7986848                es     0x2b               43
  rbp 0x7ff7609a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x79de20           7986720                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x0000000000000008    0x00007ff7609a10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7609a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It multiplies with a sign: 6 × 7 = 42. The result goes into `eax`.
- **Registers:**  `rax` was `0x6` and is now `0x2a`. `rip` was `0x7ff7609a145b` and is now `0x7ff7609a145e`. The instruction is 3 bytes long (`6b c0 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 7, line 34: `pop rcx`

*get the first number back*

```text
(gdb) x/i $rip
=> 0x7ff7609a145e <main+14>:    pop    rcx
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r8  0x7a7160           8024416              * rip    0x7ff7609a145f     <main+15>
  rbx 0x7ff7609a7040     140700454383680        r9  0x7a3628           8009256                eflags 0x202              [ IF ]
* rcx 0x8                8                      r10 0x914bebe19254     159755266003540        cs     0x33               51
  rdx 0x79dea0           7986848                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79dea0           7986848                es     0x2b               43
  rbp 0x7ff7609a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x79de20           7986720                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7609a10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7609a1470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rcx`: `8`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rcx` was `0x1` and is now `0x8`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7609a145e` and is now `0x7ff7609a145f`. The instruction is 1 byte long (`59`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `08 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 6 of 7, line 35: `add eax, ecx`

*add it*

```text
(gdb) x/i $rip
=> 0x7ff7609a145f <main+15>:    add    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x32               50                     r8  0x7a7160           8024416              * rip    0x7ff7609a1461     <main+17>
  rbx 0x7ff7609a7040     140700454383680        r9  0x7a3628           8009256              * eflags 0x212              [ AF IF ]
  rcx 0x8                8                      r10 0x914bebe19254     159755266003540        cs     0x33               51
  rdx 0x79dea0           7986848                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79dea0           7986848                es     0x2b               43
  rbp 0x7ff7609a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x79de20           7986720                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7609a10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7609a1470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `eax` held 42 (in hex `0x2a`). `ecx` holds `8`. The processor calculates 42 + 8 = 50 and puts the result into `eax`.
- **Registers:**  `rax` was `0x2a` and is now `0x32`. `rip` was `0x7ff7609a145f` and is now `0x7ff7609a1461`. The instruction is 2 bytes long (`01 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 7, line 36: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7609a1461 <main+17>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x7a7160           8024416              * rip    0x7ff7609a10c9     <__tmainCRTStartup+…
  rbx 0x7ff7609a7040     140700454383680        r9  0x7a3628           8009256                eflags 0x212              [ AF IF ]
  rcx 0x8                8                      r10 0x914bebe19254     159755266003540        cs     0x33               51
  rdx 0x79dea0           7986848                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79dea0           7986848                es     0x2b               43
  rbp 0x7ff7609a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x79de20           7986720                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7609a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7609a10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7609a1461` and is now `0x7ff7609a10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 9a 60 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `room.asm`: the source code

```nasm
;
; FILE: room.asm
;
; DESCRIPTION:
; Uses room on the stack without push.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps two numbers on the stack and adds them.
;
; @details sub makes the room, add gives it back.
;
; @param   None
; @retval  eax  the sum
;
main:
.main_Start:
  sub       rsp, 16                                             ; make room for 16 bytes
  mov       dword [rsp], 30                                     ; store the first number
  mov       dword [rsp+4], 12                                   ; store the second number
  mov       eax, [rsp]                                          ; load the first number
  add       eax, [rsp+4]                                        ; add the second number
  add       rsp, 16                                             ; give the room back
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 12       | `global main`           | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`         | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`                 | The function `main` begins here. What it does: Keeps two numbers on the stack and adds them. |
| 29       | `.main_Start:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `sub rsp, 16`           | It makes `rsp` 16 smaller. That takes 16 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 31       | `mov dword [rsp], 30`   | It copies the number 30 into the memory at the address in `rsp` (4 bytes). The old number there is gone. No flag changes. |
| 32       | `mov dword [rsp+4], 12` | It copies the number 12 into the memory at the address in `rsp` plus 4 (4 bytes). The old number there is gone. No flag changes. |
| 33       | `mov eax, [rsp]`        | It goes to the memory at the address in `rsp`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 34       | `add eax, [rsp+4]`      | It adds the number in memory at the address in `rsp` plus 4 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 35       | `add rsp, 16`           | It adds 16 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 36       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `room` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK033
PS> nasm -f win64 room.asm
PS> gcc room.obj -o room.exe
PS> gdb -q .\room.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6ca611450 in main ()
(gdb) x/i $rip
=> 0x7ff6ca611450 <main>:    sub    rsp,0x10
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 33 room
```

#### Step 1 of 7, line 30: `sub rsp, 16`

*make room for 16 bytes*

```text
(gdb) x/i $rip
=> 0x7ff6ca611450 <main>:    sub    rsp,0x10
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ca617170     140697934066032        r8  0x647160           6582624              * rip    0x7ff6ca611454     <main+4>
  rbx 0x7ff6ca617040     140697934065728        r9  0x643628           6567464                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67b58004857     200640873646167        cs     0x33               51
  rdx 0x63dea0           6545056                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63dea0           6545056                es     0x2b               43
  rbp 0x7ff6ca617048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x63de20           6544928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x00007ff6ca617040    0x0000000000000001
0x5ffe88:    0x00007ff6ca6110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6ca611470    0x00000000005ffedc
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 16 = 6291064 and puts the result into `rsp`. It makes room on the stack: 16 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe78`. `rip` was `0x7ff6ca611450` and is now `0x7ff6ca611454`. The instruction is 4 bytes long (`48 83 ec 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 7, line 31: `mov dword [rsp], 30`

*store the first number*

```text
(gdb) x/i $rip
=> 0x7ff6ca611454 <main+4>:    mov    DWORD PTR [rsp],0x1e
(gdb) x/4xb 0x5ffe78
0x5ffe78:    0x40    0x70    0x61    0xca
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ca617170     140697934066032        r8  0x647160           6582624              * rip    0x7ff6ca61145b     <main+11>
  rbx 0x7ff6ca617040     140697934065728        r9  0x643628           6567464                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67b58004857     200640873646167        cs     0x33               51
  rdx 0x63dea0           6545056                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63dea0           6545056                es     0x2b               43
  rbp 0x7ff6ca617048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe78           0x5ffe78               r15 0x63de20           6544928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x00007ff60000001e    0x0000000000000001
0x5ffe88:    0x00007ff6ca6110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6ca611470    0x00000000005ffedc
(gdb) x/4xb 0x5ffe78
0x5ffe78:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291064 (in hex `0x5ffe78`). That is the address: `0x5ffe78`. It puts the number 30 (in hex `0x1e`) into the memory at `[rsp]`. That fills 4 bytes. Before, the memory at `[rsp]` held `0xca617040`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff6ca611454` and is now `0x7ff6ca61145b`. The instruction is 7 bytes long (`c7 04 24 1e 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe78` were `40 70 61 ca` and are now `1e 00 00 00`. The lowest byte stands first. As a number that is 30 (in hex `0x1e`).

#### Step 3 of 7, line 32: `mov dword [rsp+4], 12`

*store the second number*

```text
(gdb) x/i $rip
=> 0x7ff6ca61145b <main+11>:    mov    DWORD PTR [rsp+0x4],0xc
(gdb) x/4xb 0x5ffe7c
0x5ffe7c:    0xf6    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6ca617170     140697934066032        r8  0x647160           6582624              * rip    0x7ff6ca611463     <main+19>
  rbx 0x7ff6ca617040     140697934065728        r9  0x643628           6567464                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67b58004857     200640873646167        cs     0x33               51
  rdx 0x63dea0           6545056                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63dea0           6545056                es     0x2b               43
  rbp 0x7ff6ca617048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe78           0x5ffe78               r15 0x63de20           6544928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000c0000001e    0x0000000000000001
0x5ffe88:    0x00007ff6ca6110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6ca611470    0x00000000005ffedc
(gdb) x/4xb 0x5ffe7c
0x5ffe7c:    0x0c    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291064 (in hex `0x5ffe78`). It calculates `rsp+0x4` and gets `0x5ffe7c`. It puts the number 12 (in hex `0xc`) into the memory at `[rsp+4]`. That fills 4 bytes. Before, the memory at `[rsp+4]` held 32758 (in hex `0x7ff6`). That old number is gone now.
- **Registers:**  `rip` was `0x7ff6ca61145b` and is now `0x7ff6ca611463`. The instruction is 8 bytes long (`c7 44 24 04 0c 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe7c` were `f6 7f 00 00` and are now `0c 00 00 00`. The lowest byte stands first. As a number that is 12 (in hex `0xc`).

#### Step 4 of 7, line 33: `mov eax, [rsp]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff6ca611463 <main+19>:    mov    eax,DWORD PTR [rsp]
(gdb) x/4xb 0x5ffe78
0x5ffe78:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x1e               30                     r8  0x647160           6582624              * rip    0x7ff6ca611466     <main+22>
  rbx 0x7ff6ca617040     140697934065728        r9  0x643628           6567464                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67b58004857     200640873646167        cs     0x33               51
  rdx 0x63dea0           6545056                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63dea0           6545056                es     0x2b               43
  rbp 0x7ff6ca617048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe78           0x5ffe78               r15 0x63de20           6544928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000c0000001e    0x0000000000000001
0x5ffe88:    0x00007ff6ca6110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6ca611470    0x00000000005ffedc
(gdb) x/4xb 0x5ffe78
0x5ffe78:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291064 (in hex `0x5ffe78`). That is the address: `0x5ffe78`. It copies 4 bytes from the memory at `[rsp]` into `eax`. The number is 30 (in hex `0x1e`). Before, `eax` held `0xca617170`. That old number is gone now. The memory at `[rsp]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6ca617170` and is now `0x1e`. `rip` was `0x7ff6ca611463` and is now `0x7ff6ca611466`. The instruction is 3 bytes long (`8b 04 24`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe78`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 5 of 7, line 34: `add eax, [rsp+4]`

*add the second number*

```text
(gdb) x/i $rip
=> 0x7ff6ca611466 <main+22>:    add    eax,DWORD PTR [rsp+0x4]
(gdb) x/4xb 0x5ffe7c
0x5ffe7c:    0x0c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x2a               42                     r8  0x647160           6582624              * rip    0x7ff6ca61146a     <main+26>
  rbx 0x7ff6ca617040     140697934065728        r9  0x643628           6567464              * eflags 0x212              [ AF IF ]
  rcx 0x1                1                      r10 0xb67b58004857     200640873646167        cs     0x33               51
  rdx 0x63dea0           6545056                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63dea0           6545056                es     0x2b               43
  rbp 0x7ff6ca617048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe78           0x5ffe78               r15 0x63de20           6544928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000c0000001e    0x0000000000000001
0x5ffe88:    0x00007ff6ca6110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6ca611470    0x00000000005ffedc
(gdb) x/4xb 0x5ffe7c
0x5ffe7c:    0x0c    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291064 (in hex `0x5ffe78`). It calculates `rsp+0x4` and gets `0x5ffe7c`. `eax` held 30 (in hex `0x1e`). The memory at `[rsp+4]` holds 12 (in hex `0xc`). The processor calculates 30 + 12 = 42 and puts the result into `eax`.
- **Registers:**  `rax` was `0x1e` and is now `0x2a`. `rip` was `0x7ff6ca611466` and is now `0x7ff6ca61146a`. The instruction is 4 bytes long (`03 44 24 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5ffe7c`: `0c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 12 (in hex `0xc`).

#### Step 6 of 7, line 35: `add rsp, 16`

*give the room back*

```text
(gdb) x/i $rip
=> 0x7ff6ca61146a <main+26>:    add    rsp,0x10
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r8  0x647160           6582624              * rip    0x7ff6ca61146e     <main+30>
  rbx 0x7ff6ca617040     140697934065728        r9  0x643628           6567464              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67b58004857     200640873646167        cs     0x33               51
  rdx 0x63dea0           6545056                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63dea0           6545056                es     0x2b               43
  rbp 0x7ff6ca617048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x63de20           6544928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6ca6110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6ca611470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 + 16 = 6291080 and puts the result into `rsp`. It gives 16 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe88`. `rip` was `0x7ff6ca61146a` and is now `0x7ff6ca61146e`. The instruction is 4 bytes long (`48 83 c4 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 7 of 7, line 36: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6ca61146e <main+30>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r8  0x647160           6582624              * rip    0x7ff6ca6110c9     <__tmainCRTStartup+…
  rbx 0x7ff6ca617040     140697934065728        r9  0x643628           6567464                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb67b58004857     200640873646167        cs     0x33               51
  rdx 0x63dea0           6545056                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x63dea0           6545056                es     0x2b               43
  rbp 0x7ff6ca617048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x63de20           6544928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6ca611470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6ca6110c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6ca61146e` and is now `0x7ff6ca6110c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 61 ca f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `overflow.asm`: the source code

```nasm
;
; FILE: overflow.asm
;
; DESCRIPTION:
; Fills the stack until it is full. It crashes on purpose.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Pushes the same number without end.
;
; @details At some point there is no memory left below rsp.
;
; @param   None
; @retval  None
;
main:
.main_Next:
  push      rax                                                 ; put 8 bytes on the stack
  jmp       .main_Next                                          ; and again, without end
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 12       | `global main`    | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`  | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`          | The function `main` begins here. What it does: Pushes the same number without end. |
| 29       | `.main_Next:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 30       | `push rax`       | It puts the number in `rax` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 31       | `jmp .main_Next` | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |

## `overflow` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK033
PS> nasm -f win64 overflow.asm
PS> gcc overflow.obj -o overflow.exe
PS> gdb -q .\overflow.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7d4c51450 in main ()
(gdb) x/i $rip
=> 0x7ff7d4c51450 <main>:    push   rax
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 33 overflow
```

#### Step 1 of 4, line 30: `push rax`

*put 8 bytes on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d4c51450 <main>:    push   rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4c57170     140702403359088        r8  0x737190           7565712              * rip    0x7ff7d4c51451     <main+1>
  rbx 0x7ff7d4c57040     140702403358784        r9  0x7336a8           7550632                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc7d154c23bbb     219701884107707        cs     0x33               51
  rdx 0x72dee0           7528160                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72dee0           7528160                es     0x2b               43
  rbp 0x7ff7d4c57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d4c57170    0x00007ff7d4c510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d4c51460
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7d4c57170` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7d4c51450` and is now `0x7ff7d4c51451`. The instruction is 1 byte long (`50`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `70 71 c5 d4 f7 7f 00 00`. As a number that is `0x7ff7d4c57170`.

#### Step 2 of 4, line 31: `jmp .main_Next`

*and again, without end*

```text
(gdb) x/i $rip
=> 0x7ff7d4c51451 <main+1>:    jmp    0x7ff7d4c51450 <main>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4c57170     140702403359088        r8  0x737190           7565712              * rip    0x7ff7d4c51450     <main>
  rbx 0x7ff7d4c57040     140702403358784        r9  0x7336a8           7550632                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc7d154c23bbb     219701884107707        cs     0x33               51
  rdx 0x72dee0           7528160                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72dee0           7528160                es     0x2b               43
  rbp 0x7ff7d4c57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d4c57170    0x00007ff7d4c510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d4c51460
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7d4c51451` and is now `0x7ff7d4c51450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 4, line 30: `push rax`

*put 8 bytes on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d4c51450 <main>:    push   rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4c57170     140702403359088        r8  0x737190           7565712              * rip    0x7ff7d4c51451     <main+1>
  rbx 0x7ff7d4c57040     140702403358784        r9  0x7336a8           7550632                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc7d154c23bbb     219701884107707        cs     0x33               51
  rdx 0x72dee0           7528160                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72dee0           7528160                es     0x2b               43
  rbp 0x7ff7d4c57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x00007ff7d4c57170    0x00007ff7d4c57170
0x5ffe88:    0x00007ff7d4c510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d4c51460    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `0x7ff7d4c57170` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7d4c51450` and is now `0x7ff7d4c51451`. The instruction is 1 byte long (`50`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `70 71 c5 d4 f7 7f 00 00`. As a number that is `0x7ff7d4c57170`.

#### Step 4 of 4, line 31: `jmp .main_Next`

*and again, without end*

```text
(gdb) x/i $rip
=> 0x7ff7d4c51451 <main+1>:    jmp    0x7ff7d4c51450 <main>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4c57170     140702403359088        r8  0x737190           7565712              * rip    0x7ff7d4c51450     <main>
  rbx 0x7ff7d4c57040     140702403358784        r9  0x7336a8           7550632                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc7d154c23bbb     219701884107707        cs     0x33               51
  rdx 0x72dee0           7528160                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72dee0           7528160                es     0x2b               43
  rbp 0x7ff7d4c57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe78           0x5ffe78               r15 0x72de50           7528016                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x00007ff7d4c57170    0x00007ff7d4c57170
0x5ffe88:    0x00007ff7d4c510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d4c51460    0x00000000005ffedc
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7d4c51451` and is now `0x7ff7d4c51450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

This program goes on. But from here on it only repeats lines that you have already seen, with other numbers. So we stop here.

---

## `digits.asm`: the source code

```nasm
;
; FILE: digits.asm
;
; DESCRIPTION:
; Shows the digits of a number in the right order.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 507                           ; number to show
BASE                          equ 10                            ; divide by this

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Turns a number into letters.
;
; @details Division finds the last digit first. The stack turns the order around.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, NUMBER                                         ; load the number
  mov       r12d, BASE                                          ; load the divisor
  mov       r13d, 0                                             ; no digit is on the stack
.main_Split:
  mov       eax, ebx                                            ; load what is left
  xor       edx, edx                                            ; clear the upper half
  div       r12d                                                ; edx is the last digit
  mov       ebx, eax                                            ; keep the rest
  push      rdx                                                 ; put the digit on the stack
  inc       r13d                                                ; count it
  cmp       ebx, 0                                              ; is anything left?
  jne       .main_Split                                         ; yes, go on
.main_Show:
  pop       rcx                                                 ; take the last digit off
  add       ecx, '0'                                            ; turn it into a letter
  call      Put                                                 ; show it
  dec       r13d                                                ; one digit less
  jnz       .main_Show                                          ; repeat for all digits
.main_End:
  mov       ecx, 10                                             ; load the code for a new line
  call      Put                                                 ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows

;
; @brief   Shows one letter.
;
; @details rsp may lie anywhere, so it is rounded down first. rbp keeps the old one.
;
; @param   ecx  the letter
; @retval  None
;
Put:
.Put_Push_Registers:
  push      rbp                                                 ; push rbp to the stack
  mov       rbp, rsp                                            ; remember where rsp is
  and       rsp, -16                                            ; round down to 16 bytes
  sub       rsp, 32                                             ; reserve space on the stack
.Put_Show:
  call      putchar                                             ; show the letter
.Put_Pop_Registers:
  mov       rsp, rbp                                            ; go back to the old place
  pop       rbp                                                 ; pop rbp from the stack
  ret                                                           ; return to caller
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 12       | `default rel`           | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern putchar`        | `putchar` is not in this file. The linker finds it in a library. |
| 16       | `global main`           | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `NUMBER equ 507`        | It gives a number a name: `NUMBER` means `507` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `BASE equ 10`           | It gives a number a name: `BASE` means `10` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .text`         | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 35       | `main:`                 | The function `main` begins here. What it does: Turns a number into letters. |
| 36       | `.main_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 37       | `push rbx`              | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 38       | `push r12`              | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 39       | `push r13`              | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 40       | `sub rsp, 32`           | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 41       | `mov ebx, NUMBER`       | It puts the number `NUMBER` (that is 507) into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 42       | `mov r12d, BASE`        | It puts the number `BASE` (that is 10) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 43       | `mov r13d, 0`           | It puts the number 0 into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 44       | `.main_Split:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Split`. |
| 45       | `mov eax, ebx`          | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 46       | `xor edx, edx`          | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 47       | `div r12d`              | It divides the number in `edx` and `eax` together by the number in `r12d`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 48       | `mov ebx, eax`          | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 49       | `push rdx`              | It puts the number in `rdx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 50       | `inc r13d`              | It adds 1 to `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 51       | `cmp ebx, 0`            | It compares the number in `ebx` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 52       | `jne .main_Split`       | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Split`. If no, it simply goes on with the next line. |
| 53       | `.main_Show:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 54       | `pop rcx`               | It takes the top number from the stack and puts it into `rcx`, then `rsp` becomes 8 larger. No flag changes. |
| 55       | `add ecx, '0'`          | It adds the letter 0 (code 48) to `ecx` (4 bytes). The sum stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 56       | `call Put`              | It calls the function `Put`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Put`. When `Put` is done, its `ret` comes back to the next line. What `Put` does: Shows one letter. |
| 57       | `dec r13d`              | It subtracts 1 from `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 58       | `jnz .main_Show`        | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Show`. If no, it simply goes on with the next line. |
| 59       | `.main_End:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_End`. |
| 60       | `mov ecx, 10`           | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 61       | `call Put`              | It calls the function `Put`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Put`. When `Put` is done, its `ret` comes back to the next line. What `Put` does: Shows one letter. |
| 62       | `.main_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 63       | `xor eax, eax`          | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 64       | `add rsp, 32`           | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 65       | `pop r13`               | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 66       | `pop r12`               | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 67       | `pop rbx`               | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 68       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 78       | `Put:`                  | The function `Put` begins here. What it does: Shows one letter. |
| 79       | `.Put_Push_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Push_Registers`. |
| 80       | `push rbp`              | It puts the number in `rbp` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 81       | `mov rbp, rsp`          | It copies the number in `rsp` into `rbp`. `rsp` keeps its number, the old number in `rbp` is gone. No flag changes. |
| 82       | `and rsp, -16`          | It keeps the bits of `rsp` where the number -16 also has a 1, and sets all others to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 83       | `sub rsp, 32`           | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 84       | `.Put_Show:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Show`. |
| 85       | `call putchar`          | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 86       | `.Put_Pop_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Pop_Registers`. |
| 87       | `mov rsp, rbp`          | It copies the number in `rbp` into `rsp`. `rbp` keeps its number, the old number in `rsp` is gone. No flag changes. |
| 88       | `pop rbp`               | It takes the top number from the stack and puts it into `rbp`, then `rsp` becomes 8 larger. No flag changes. |
| 89       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `digits` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK033
PS> nasm -f win64 digits.asm
PS> gcc digits.obj -o digits.exe
PS> gdb -q .\digits.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff787d01450 in main ()
(gdb) x/i $rip
=> 0x7ff787d01450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 33 digits
```

The other steps follow in [Week 34a](../WEEK034/WEEK034a.md).

---

## More Programs

The extra book [24-stack.pdf](../textbook/steps/24-stack.pdf) shows the steps of the other programs of this chapter, too: `broken` (5), `calculator` (16), `fixed` (6), `order` (7), `trace` (8), `undo` (11).

[Back to Week 33](WEEK033.md)
