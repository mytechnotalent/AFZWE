# Week 42a: Every Line and Every Step in GDB

This is the second notebook of [Week 42](WEEK042.md), *Recursion: Functions That Call Themselves*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `depth.asm`: the source code

```nasm
;
; FILE: depth.asm
;
; DESCRIPTION:
; Shows the way down and the way up.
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
Text_Down:
  db        "%*sdown %d", 10, 0                                 ; line for the way down
Text_Up:
  db        "%*sup   %d", 10, 0                                 ; line for the way up
Text_Empty:
  db        0                                                   ; a text without letters

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a line, dives deeper, and shows another line.
;
; @details Everything behind the call waits until all deeper calls are done.
;
; @param   ecx  n
; @param   edx  spaces in front of the line
; @retval  None
;
Dive:
.Dive_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep n
  mov       r12d, edx                                           ; keep the number of spaces
.Dive_Down:
  lea       r8, [Text_Empty]                                    ; load address of the empty text
  mov       r9d, ebx                                            ; load n
  mov       edx, r12d                                           ; load the number of spaces
  lea       rcx, [Text_Down]                                    ; load address of the line
  call      printf                                              ; show it
  cmp       ebx, 1                                              ; is this the bottom?
  jle       .Dive_Up                                            ; yes, turn around
.Dive_Deeper:
  lea       ecx, [rbx-1]                                        ; load n - 1
  lea       edx, [r12+2]                                        ; two more spaces
  call      Dive                                                ; dive deeper
.Dive_Up:
  lea       r8, [Text_Empty]                                    ; load address of the empty text
  mov       r9d, ebx                                            ; load n
  mov       edx, r12d                                           ; load the number of spaces
  lea       rcx, [Text_Up]                                      ; load address of the line
  call      printf                                              ; show it
.Dive_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Dives three levels deep.
;
; @details The first line begins at the left.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 3                                              ; load the depth
  mov       edx, 0                                              ; no spaces
  call      Dive                                                ; begin
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                 | **What it does**                                             |
| -------- | ------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`            | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`          | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`            | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`          | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text_Down:`             | A name for the memory that follows. In the code, `Text_Down` is the address of its first byte, and `[Text_Down]` is what lies there. |
| 24       | `db "%*sdown %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 25       | `Text_Up:`               | A name for the memory that follows. In the code, `Text_Up` is the address of its first byte, and `[Text_Up]` is what lies there. |
| 26       | `db "%*sup %d", 10, 0`   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Empty:`            | A name for the memory that follows. In the code, `Text_Empty` is the address of its first byte, and `[Text_Empty]` is what lies there. |
| 28       | `db 0`                   | It writes a number into memory. `db` means 1 byte for each number. |
| 34       | `section .text`          | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 45       | `Dive:`                  | The function `Dive` begins here. What it does: Shows a line, dives deeper, and shows another line. |
| 46       | `.Dive_Push_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Dive_Push_Registers`. |
| 47       | `push rbx`               | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `push r12`               | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 49       | `sub rsp, 40`            | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 50       | `mov ebx, ecx`           | It copies the number in `ecx` into `ebx`. `ecx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 51       | `mov r12d, edx`          | It copies the number in `edx` into `r12d`. `edx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 52       | `.Dive_Down:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Dive_Down`. |
| 53       | `lea r8, [Text_Empty]`   | It works out the address of `Text_Empty` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `mov r9d, ebx`           | It copies the number in `ebx` into `r9d`. `ebx` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 55       | `mov edx, r12d`          | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 56       | `lea rcx, [Text_Down]`   | It works out the address of `Text_Down` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `call printf`            | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 58       | `cmp ebx, 1`             | It compares the number in `ebx` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 59       | `jle .Dive_Up`           | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.Dive_Up`. If no, it simply goes on with the next line. |
| 60       | `.Dive_Deeper:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Dive_Deeper`. |
| 61       | `lea ecx, [rbx-1]`       | It works out the address in `rbx` minus 1 and puts this address into `ecx`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `lea edx, [r12+2]`       | It works out the address in `r12` plus 2 and puts this address into `edx`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `call Dive`              | It calls the function `Dive`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Dive`. When `Dive` is done, its `ret` comes back to the next line. What `Dive` does: Shows a line, dives deeper, and shows another line. |
| 64       | `.Dive_Up:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Dive_Up`. |
| 65       | `lea r8, [Text_Empty]`   | It works out the address of `Text_Empty` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `mov r9d, ebx`           | It copies the number in `ebx` into `r9d`. `ebx` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 67       | `mov edx, r12d`          | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 68       | `lea rcx, [Text_Up]`     | It works out the address of `Text_Up` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `call printf`            | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 70       | `.Dive_Pop_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Dive_Pop_Registers`. |
| 71       | `add rsp, 40`            | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 72       | `pop r12`                | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 73       | `pop rbx`                | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 74       | `ret`                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 84       | `main:`                  | The function `main` begins here. What it does: Dives three levels deep. |
| 85       | `.main_Push_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 86       | `sub rsp, 40`            | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 87       | `mov ecx, 3`             | It puts the number 3 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 88       | `mov edx, 0`             | It puts the number 0 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 89       | `call Dive`              | It calls the function `Dive`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Dive`. When `Dive` is done, its `ret` comes back to the next line. What `Dive` does: Shows a line, dives deeper, and shows another line. |
| 90       | `.main_Pop_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 91       | `xor eax, eax`           | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 92       | `add rsp, 40`            | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 93       | `ret`                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `depth` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK042
PS> nasm -f win64 depth.asm
PS> gcc depth.obj -o depth.exe
PS> gdb -q .\depth.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7113914a8 in main ()
(gdb) x/i $rip
=> 0x7ff7113914a8 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 42 depth
```

#### Step 1 of 76, line 86: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7113914a8 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928        r8  0x6b71f0           7041520              * rip    0x7ff7113914ac     <main+4>
  rbx 0x7ff711397040     140699122626624        r9  0x6b3718           7026456                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x43e1c26b1214     74636908499476         cs     0x33               51
  rdx 0x6adef0           7003888                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff711397040
0x5ffe80:    0x0000000000000001    0x00007ff7113910c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff7113914a8` and is now `0x7ff7113914ac`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 76, line 87: `mov ecx, 3`

*load the depth*

```text
(gdb) x/i $rip
=> 0x7ff7113914ac <main+4>:    mov    ecx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928        r8  0x6b71f0           7041520              * rip    0x7ff7113914b1     <main+9>
  rbx 0x7ff711397040     140699122626624        r9  0x6b3718           7026456                eflags 0x206              [ PF IF ]
* rcx 0x3                3                      r10 0x43e1c26b1214     74636908499476         cs     0x33               51
  rdx 0x6adef0           7003888                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff711397040
0x5ffe80:    0x0000000000000001    0x00007ff7113910c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It puts the number `3` into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x3`. `rip` was `0x7ff7113914ac` and is now `0x7ff7113914b1`. The instruction is 5 bytes long (`b9 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 76, line 88: `mov edx, 0`

*no spaces*

```text
(gdb) x/i $rip
=> 0x7ff7113914b1 <main+9>:    mov    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928        r8  0x6b71f0           7041520              * rip    0x7ff7113914b6     <main+14>
  rbx 0x7ff711397040     140699122626624        r9  0x6b3718           7026456                eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x43e1c26b1214     74636908499476         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff711397040
0x5ffe80:    0x0000000000000001    0x00007ff7113910c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It puts the number `0` into `edx`. That fills 4 bytes. Before, `edx` held `0x6adef0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6adef0` and is now `0x0`. `rip` was `0x7ff7113914b1` and is now `0x7ff7113914b6`. The instruction is 5 bytes long (`ba 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 76, line 89: `call Dive`

*begin*

```text
(gdb) x/i $rip
=> 0x7ff7113914b6 <main+14>:    call   0x7ff711391450 <Dive.Dive_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928        r8  0x6b71f0           7041520              * rip    0x7ff711391450     <Dive.Dive_Push_Reg…
  rbx 0x7ff711397040     140699122626624        r9  0x6b3718           7026456                eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x43e1c26b1214     74636908499476         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7113914bb    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff711397040    0x0000000000000001
0x5ffe88:    0x00007ff7113910c9    0x00007ff700000002
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7113914bb`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Dive`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7113914b6` and is now `0x7ff711391450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `bb 14 39 11 f7 7f 00 00`. As a number that is `0x7ff7113914bb`.

#### Step 5 of 76, line 47: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff711391450 <Dive.Dive_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928        r8  0x6b71f0           7041520              * rip    0x7ff711391451     <Dive.Dive_Push_Reg…
  rbx 0x7ff711397040     140699122626624        r9  0x6b3718           7026456                eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x43e1c26b1214     74636908499476         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff711397040
0x5ffe80:    0x0000000000000001    0x00007ff7113910c9
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff711397040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff711391450` and is now `0x7ff711391451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 39 11 f7 7f 00 00`. As a number that is `0x7ff711397040`.

#### Step 6 of 76, line 48: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff711391451 <Dive.Dive_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928        r8  0x6b71f0           7041520              * rip    0x7ff711391453     <Dive.Dive_Push_Reg…
  rbx 0x7ff711397040     140699122626624        r9  0x6b3718           7026456                eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x43e1c26b1214     74636908499476         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff711397040
0x5ffe58:    0x00007ff7113914bb    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff711397040    0x0000000000000001
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff711391451` and is now `0x7ff711391453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 7 of 76, line 49: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff711391453 <Dive.Dive_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928        r8  0x6b71f0           7041520              * rip    0x7ff711391457     <Dive.Dive_Push_Reg…
  rbx 0x7ff711397040     140699122626624        r9  0x6b3718           7026456              * eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x43e1c26b1214     74636908499476         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff711391453` and is now `0x7ff711391457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 76, line 50: `mov ebx, ecx`

*keep n*

```text
(gdb) x/i $rip
=> 0x7ff711391457 <Dive.Dive_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928        r8  0x6b71f0           7041520              * rip    0x7ff711391459     <Dive.Dive_Push_Reg…
* rbx 0x3                3                      r9  0x6b3718           7026456                eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x43e1c26b1214     74636908499476         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `3`. Before, `ebx` held `0x11397040`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff711397040` and is now `0x3`. `rip` was `0x7ff711391457` and is now `0x7ff711391459`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 76, line 51: `mov r12d, edx`

*keep the number of spaces*

```text
(gdb) x/i $rip
=> 0x7ff711391459 <Dive.Dive_Push_Registers+9>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928        r8  0x6b71f0           7041520              * rip    0x7ff71139145c     <Dive.Dive_Down>
  rbx 0x3                3                      r9  0x6b3718           7026456                eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x43e1c26b1214     74636908499476         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is `0`. Before, `r12d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff711391459` and is now `0x7ff71139145c`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 76, line 53: `lea r8, [Text_Empty]`

*load address of the empty text*

```text
(gdb) x/i $rip
=> 0x7ff71139145c <Dive.Dive_Down>:    lea    r8,[rip+0x1bb5]        # 0x7ff711393018 <Text_Empty>
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928      * r8  0x7ff711393018     140699122610200      * rip    0x7ff711391463     <Dive.Dive_Down+7>
  rbx 0x3                3                      r9  0x6b3718           7026456                eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x43e1c26b1214     74636908499476         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff711393018` goes into `r8`. This is the address of `Text_Empty`.
- **Registers:**  `r8` was `0x6b71f0` and is now `0x7ff711393018`. `rip` was `0x7ff71139145c` and is now `0x7ff711391463`. The instruction is 7 bytes long (`4c 8d 05 b5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 76, line 54: `mov r9d, ebx`

*load n*

```text
(gdb) x/i $rip
=> 0x7ff711391463 <Dive.Dive_Down+7>:    mov    r9d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928        r8  0x7ff711393018     140699122610200      * rip    0x7ff711391466     <Dive.Dive_Down+10>
  rbx 0x3                3                    * r9  0x3                3                      eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x43e1c26b1214     74636908499476         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r9d`. The number is `3`. Before, `r9d` held `0x6b3718`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x6b3718` and is now `0x3`. `rip` was `0x7ff711391463` and is now `0x7ff711391466`. The instruction is 3 bytes long (`41 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 76, line 55: `mov edx, r12d`

*load the number of spaces*

```text
(gdb) x/i $rip
=> 0x7ff711391466 <Dive.Dive_Down+10>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928        r8  0x7ff711393018     140699122610200      * rip    0x7ff711391469     <Dive.Dive_Down+13>
  rbx 0x3                3                      r9  0x3                3                      eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x43e1c26b1214     74636908499476         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff711391466` and is now `0x7ff711391469`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 76, line 56: `lea rcx, [Text_Down]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff711391469 <Dive.Dive_Down+13>:    lea    rcx,[rip+0x1b90]        # 0x7ff711393000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff711397170     140699122626928        r8  0x7ff711393018     140699122610200      * rip    0x7ff711391470     <Dive.Dive_Down+20>
  rbx 0x3                3                      r9  0x3                3                      eflags 0x202              [ IF ]
* rcx 0x7ff711393000     140699122610176        r10 0x43e1c26b1214     74636908499476         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff711393000` goes into `rcx`. This is the address of `Text_Down`.
- **Registers:**  `rcx` was `0x3` and is now `0x7ff711393000`. `rip` was `0x7ff711391469` and is now `0x7ff711391470`. The instruction is 7 bytes long (`48 8d 0d 90 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 76, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff711391470 <Dive.Dive_Down+20>:    call   0x7ff711392620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391475     <Dive.Dive_Down+25>
  rbx 0x3                3                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff711397170` and is now `0x7`. `rcx` was `0x7ff711393000` and is now `0x5ffd70`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x7ff711393018` and is now `0x7ffffffffffffffc`. `r9` was `0x3` and is now `0x2042`. `r10` was `0x43e1c26b1214` and is now `0x5ffa3f`. `r11` was `0x5ffe88` and is now `0x5ffc70`. `rip` was `0x7ff711391470` and is now `0x7ff711391475`. The instruction is 5 bytes long (`e8 ab 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 76, line 58: `cmp ebx, 1`

*is this the bottom?*

```text
(gdb) x/i $rip
=> 0x7ff711391475 <Dive.Dive_Down+25>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391478     <Dive.Dive_Down+28>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `1`. Secretly it subtracts: 3 − 1 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff711391475` and is now `0x7ff711391478`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 76, line 59: `jle .Dive_Up`

*yes, turn around*

```text
(gdb) x/i $rip
=> 0x7ff711391478 <Dive.Dive_Down+28>:    jle    0x7ff711391487 <Dive.Dive_Up>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71139147a     <Dive.Dive_Deeper>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff711391478` and is now `0x7ff71139147a`. The instruction is 2 bytes long (`7e 0d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 76, line 61: `lea ecx, [rbx-1]`

*load n - 1*

```text
(gdb) x/i $rip
=> 0x7ff71139147a <Dive.Dive_Deeper>:    lea    ecx,[rbx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71139147d     <Dive.Dive_Deeper+3>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x2                2                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `3`. The result `2` goes into `ecx`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x2`. `rip` was `0x7ff71139147a` and is now `0x7ff71139147d`. The instruction is 3 bytes long (`8d 4b ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 76, line 62: `lea edx, [r12+2]`

*two more spaces*

```text
(gdb) x/i $rip
=> 0x7ff71139147d <Dive.Dive_Deeper+3>:    lea    edx,[r12+0x2]
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391482     <Dive.Dive_Deeper+8>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds `0`. The result `2` goes into `edx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff71139147d` and is now `0x7ff711391482`. The instruction is 5 bytes long (`41 8d 54 24 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 76, line 63: `call Dive`

*dive deeper*

```text
(gdb) x/i $rip
=> 0x7ff711391482 <Dive.Dive_Deeper+8>:    call   0x7ff711391450 <Dive.Dive_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391450     <Dive.Dive_Push_Reg…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe18           0x5ffe18               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff711391487    0x00000000005ffe90
0x5ffe28:    0x0000000000000000    0x00007ff711393018
0x5ffe38:    0x0000000000000003    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x00007ff711397040
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff711391487`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Dive`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe18`. `rip` was `0x7ff711391482` and is now `0x7ff711391450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe18`, holds `87 14 39 11 f7 7f 00 00`. As a number that is `0x7ff711391487`.

#### Step 20 of 76, line 47: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff711391450 <Dive.Dive_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391451     <Dive.Dive_Push_Reg…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x0000000000000003    0x00007ff711391487
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe18` becomes `0x5ffe10`. Then the number `3` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe18` and is now `0x5ffe10`. `rip` was `0x7ff711391450` and is now `0x7ff711391451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe10`, holds `03 00 00 00 00 00 00 00`. As a number that is `3`.

#### Step 21 of 76, line 48: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff711391451 <Dive.Dive_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391453     <Dive.Dive_Push_Reg…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe08           0x5ffe08               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe08:    0x0000000000000000    0x0000000000000003
0x5ffe18:    0x00007ff711391487    0x00000000005ffe90
0x5ffe28:    0x0000000000000000    0x00007ff711393018
0x5ffe38:    0x0000000000000003    0x000000000000003e
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe10` becomes `0x5ffe08`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe08`. `rip` was `0x7ff711391451` and is now `0x7ff711391453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe08`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 22 of 76, line 49: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff711391453 <Dive.Dive_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391457     <Dive.Dive_Push_Reg…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006ade70    0x00000000005ffe28
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `rsp` held 6290952 (in hex `0x5ffe08`). The processor calculates 6290952 − 40 = 6290912 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe08` and is now `0x5ffde0`. `rip` was `0x7ff711391453` and is now `0x7ff711391457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 76, line 50: `mov ebx, ecx`

*keep n*

```text
(gdb) x/i $rip
=> 0x7ff711391457 <Dive.Dive_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391459     <Dive.Dive_Push_Reg…
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006ade70    0x00000000005ffe28
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `2`. Before, `ebx` held `3`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x3` and is now `0x2`. `rip` was `0x7ff711391457` and is now `0x7ff711391459`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 76, line 51: `mov r12d, edx`

*keep the number of spaces*

```text
(gdb) x/i $rip
=> 0x7ff711391459 <Dive.Dive_Push_Registers+9>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71139145c     <Dive.Dive_Down>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006ade70    0x00000000005ffe28
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is `2`. Before, `r12d` held `0`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x0` and is now `0x2`. `rip` was `0x7ff711391459` and is now `0x7ff71139145c`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 76, line 53: `lea r8, [Text_Empty]`

*load address of the empty text*

```text
(gdb) x/i $rip
=> 0x7ff71139145c <Dive.Dive_Down>:    lea    r8,[rip+0x1bb5]        # 0x7ff711393018 <Text_Empty>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                    * r8  0x7ff711393018     140699122610200      * rip    0x7ff711391463     <Dive.Dive_Down+7>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006ade70    0x00000000005ffe28
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff711393018` goes into `r8`. This is the address of `Text_Empty`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x7ff711393018`. `rip` was `0x7ff71139145c` and is now `0x7ff711391463`. The instruction is 7 bytes long (`4c 8d 05 b5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 76, line 54: `mov r9d, ebx`

*load n*

```text
(gdb) x/i $rip
=> 0x7ff711391463 <Dive.Dive_Down+7>:    mov    r9d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ff711393018     140699122610200      * rip    0x7ff711391466     <Dive.Dive_Down+10>
  rbx 0x2                2                    * r9  0x2                2                      eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006ade70    0x00000000005ffe28
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r9d`. The number is `2`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x2`. `rip` was `0x7ff711391463` and is now `0x7ff711391466`. The instruction is 3 bytes long (`41 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 76, line 55: `mov edx, r12d`

*load the number of spaces*

```text
(gdb) x/i $rip
=> 0x7ff711391466 <Dive.Dive_Down+10>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ff711393018     140699122610200      * rip    0x7ff711391469     <Dive.Dive_Down+13>
  rbx 0x2                2                      r9  0x2                2                      eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006ade70    0x00000000005ffe28
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `2`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff711391466` and is now `0x7ff711391469`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 76, line 56: `lea rcx, [Text_Down]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff711391469 <Dive.Dive_Down+13>:    lea    rcx,[rip+0x1b90]        # 0x7ff711393000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ff711393018     140699122610200      * rip    0x7ff711391470     <Dive.Dive_Down+20>
  rbx 0x2                2                      r9  0x2                2                      eflags 0x202              [ IF ]
* rcx 0x7ff711393000     140699122610176        r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x00007ffd15eb9315
0x5ffdf0:    0x00000000006ade70    0x00000000005ffe28
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff711393000` goes into `rcx`. This is the address of `Text_Down`.
- **Registers:**  `rcx` was `0x2` and is now `0x7ff711393000`. `rip` was `0x7ff711391469` and is now `0x7ff711391470`. The instruction is 7 bytes long (`48 8d 0d 90 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 76, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff711391470 <Dive.Dive_Down+20>:    call   0x7ff711392620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x9                9                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391475     <Dive.Dive_Down+25>
  rbx 0x2                2                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd30           6290736              * r10 0x5ff9ff           6289919                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7` and is now `0x9`. `rcx` was `0x7ff711393000` and is now `0x5ffd30`. `rdx` was `0x2` and is now `0x10000`. `r8` was `0x7ff711393018` and is now `0x7ffffffffffffffc`. `r9` was `0x2` and is now `0x2042`. `r10` was `0x5ffa3f` and is now `0x5ff9ff`. `r11` was `0x5ffc70` and is now `0x5ffc30`. `rip` was `0x7ff711391470` and is now `0x7ff711391475`. The instruction is 5 bytes long (`e8 ab 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 76, line 58: `cmp ebx, 1`

*is this the bottom?*

```text
(gdb) x/i $rip
=> 0x7ff711391475 <Dive.Dive_Down+25>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391478     <Dive.Dive_Down+28>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `1`. Secretly it subtracts: 2 − 1 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff711391475` and is now `0x7ff711391478`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 76, line 59: `jle .Dive_Up`

*yes, turn around*

```text
(gdb) x/i $rip
=> 0x7ff711391478 <Dive.Dive_Down+28>:    jle    0x7ff711391487 <Dive.Dive_Up>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71139147a     <Dive.Dive_Deeper>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff711391478` and is now `0x7ff71139147a`. The instruction is 2 bytes long (`7e 0d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 76, line 61: `lea ecx, [rbx-1]`

*load n - 1*

```text
(gdb) x/i $rip
=> 0x7ff71139147a <Dive.Dive_Deeper>:    lea    ecx,[rbx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71139147d     <Dive.Dive_Deeper+3>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `2`. The result `1` goes into `ecx`.
- **Registers:**  `rcx` was `0x5ffd30` and is now `0x1`. `rip` was `0x7ff71139147a` and is now `0x7ff71139147d`. The instruction is 3 bytes long (`8d 4b ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 76, line 62: `lea edx, [r12+2]`

*two more spaces*

```text
(gdb) x/i $rip
=> 0x7ff71139147d <Dive.Dive_Deeper+3>:    lea    edx,[r12+0x2]
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391482     <Dive.Dive_Deeper+8>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ff9ff           6289919                cs     0x33               51
* rdx 0x4                4                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds `2`. The result `4` goes into `edx`.
- **Registers:**  `rdx` was `0x10000` and is now `0x4`. `rip` was `0x7ff71139147d` and is now `0x7ff711391482`. The instruction is 5 bytes long (`41 8d 54 24 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 76, line 63: `call Dive`

*dive deeper*

```text
(gdb) x/i $rip
=> 0x7ff711391482 <Dive.Dive_Deeper+8>:    call   0x7ff711391450 <Dive.Dive_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391450     <Dive.Dive_Push_Reg…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd8           0x5ffdd8               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd8:    0x00007ff711391487    0x00000000005ffe28
0x5ffde8:    0x0000000000000002    0x00007ff711393018
0x5ffdf8:    0x0000000000000002    0x0000000000000003
0x5ffe08:    0x0000000000000000    0x0000000000000003
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff711391487`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Dive`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffde0` and is now `0x5ffdd8`. `rip` was `0x7ff711391482` and is now `0x7ff711391450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdd8`, holds `87 14 39 11 f7 7f 00 00`. As a number that is `0x7ff711391487`.

#### Step 35 of 76, line 47: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff711391450 <Dive.Dive_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391451     <Dive.Dive_Push_Reg…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd0           0x5ffdd0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffdd8` becomes `0x5ffdd0`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffdd8` and is now `0x5ffdd0`. `rip` was `0x7ff711391450` and is now `0x7ff711391451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdd0`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 36 of 76, line 48: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff711391451 <Dive.Dive_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391453     <Dive.Dive_Push_Reg…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x0000000000000002    0x0000000000000002
0x5ffdd8:    0x00007ff711391487    0x00000000005ffe28
0x5ffde8:    0x0000000000000002    0x00007ff711393018
0x5ffdf8:    0x0000000000000002    0x0000000000000003
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffdd0` becomes `0x5ffdc8`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffdd0` and is now `0x5ffdc8`. `rip` was `0x7ff711391451` and is now `0x7ff711391453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdc8`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 37 of 76, line 49: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff711391453 <Dive.Dive_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391457     <Dive.Dive_Push_Reg…
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000000
0x5ffdb0:    0x00007ff711393000    0x00000000005ffde8
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `rsp` held 6290888 (in hex `0x5ffdc8`). The processor calculates 6290888 − 40 = 6290848 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffda0`. `rip` was `0x7ff711391453` and is now `0x7ff711391457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 38 of 76, line 50: `mov ebx, ecx`

*keep n*

```text
(gdb) x/i $rip
=> 0x7ff711391457 <Dive.Dive_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391459     <Dive.Dive_Push_Reg…
* rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000000
0x5ffdb0:    0x00007ff711393000    0x00000000005ffde8
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `1`. Before, `ebx` held `2`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x2` and is now `0x1`. `rip` was `0x7ff711391457` and is now `0x7ff711391459`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 76, line 51: `mov r12d, edx`

*keep the number of spaces*

```text
(gdb) x/i $rip
=> 0x7ff711391459 <Dive.Dive_Push_Registers+9>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71139145c     <Dive.Dive_Down>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000000
0x5ffdb0:    0x00007ff711393000    0x00000000005ffde8
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is `4`. Before, `r12d` held `2`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x2` and is now `0x4`. `rip` was `0x7ff711391459` and is now `0x7ff71139145c`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 76, line 53: `lea r8, [Text_Empty]`

*load address of the empty text*

```text
(gdb) x/i $rip
=> 0x7ff71139145c <Dive.Dive_Down>:    lea    r8,[rip+0x1bb5]        # 0x7ff711393018 <Text_Empty>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                    * r8  0x7ff711393018     140699122610200      * rip    0x7ff711391463     <Dive.Dive_Down+7>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000000
0x5ffdb0:    0x00007ff711393000    0x00000000005ffde8
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff711393018` goes into `r8`. This is the address of `Text_Empty`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x7ff711393018`. `rip` was `0x7ff71139145c` and is now `0x7ff711391463`. The instruction is 7 bytes long (`4c 8d 05 b5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 76, line 54: `mov r9d, ebx`

*load n*

```text
(gdb) x/i $rip
=> 0x7ff711391463 <Dive.Dive_Down+7>:    mov    r9d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ff711393018     140699122610200      * rip    0x7ff711391466     <Dive.Dive_Down+10>
  rbx 0x1                1                    * r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000000
0x5ffdb0:    0x00007ff711393000    0x00000000005ffde8
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r9d`. The number is `1`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x1`. `rip` was `0x7ff711391463` and is now `0x7ff711391466`. The instruction is 3 bytes long (`41 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 76, line 55: `mov edx, r12d`

*load the number of spaces*

```text
(gdb) x/i $rip
=> 0x7ff711391466 <Dive.Dive_Down+10>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ff711393018     140699122610200      * rip    0x7ff711391469     <Dive.Dive_Down+13>
  rbx 0x1                1                      r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000000
0x5ffdb0:    0x00007ff711393000    0x00000000005ffde8
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `4`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff711391466` and is now `0x7ff711391469`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 76, line 56: `lea rcx, [Text_Down]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff711391469 <Dive.Dive_Down+13>:    lea    rcx,[rip+0x1b90]        # 0x7ff711393000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ff711393018     140699122610200      * rip    0x7ff711391470     <Dive.Dive_Down+20>
  rbx 0x1                1                      r9  0x1                1                      eflags 0x206              [ PF IF ]
* rcx 0x7ff711393000     140699122610176        r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000000
0x5ffdb0:    0x00007ff711393000    0x00000000005ffde8
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff711393000` goes into `rcx`. This is the address of `Text_Down`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff711393000`. `rip` was `0x7ff711391469` and is now `0x7ff711391470`. The instruction is 7 bytes long (`48 8d 0d 90 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 76, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff711391470 <Dive.Dive_Down+20>:    call   0x7ff711392620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391475     <Dive.Dive_Down+25>
  rbx 0x1                1                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffcf0           6290672              * r10 0x5ff9bf           6289855                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000004
0x5ffdb0:    0x00007ff711393018    0x0000000000000001
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x9` and is now `0xb`. `rcx` was `0x7ff711393000` and is now `0x5ffcf0`. `rdx` was `0x4` and is now `0x10000`. `r8` was `0x7ff711393018` and is now `0x7ffffffffffffffc`. `r9` was `0x1` and is now `0x2042`. `r10` was `0x5ff9ff` and is now `0x5ff9bf`. `r11` was `0x5ffc30` and is now `0x5ffbf0`. `rip` was `0x7ff711391470` and is now `0x7ff711391475`. The instruction is 5 bytes long (`e8 ab 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 76, line 58: `cmp ebx, 1`

*is this the bottom?*

```text
(gdb) x/i $rip
=> 0x7ff711391475 <Dive.Dive_Down+25>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391478     <Dive.Dive_Down+28>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000004
0x5ffdb0:    0x00007ff711393018    0x0000000000000001
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff711391475` and is now `0x7ff711391478`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 76, line 59: `jle .Dive_Up`

*yes, turn around*

```text
(gdb) x/i $rip
=> 0x7ff711391478 <Dive.Dive_Down+28>:    jle    0x7ff711391487 <Dive.Dive_Up>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391487     <Dive.Dive_Up>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000004
0x5ffdb0:    0x00007ff711393018    0x0000000000000001
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Dive_Up`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff711391478` and is now `0x7ff711391487`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 76, line 65: `lea r8, [Text_Empty]`

*load address of the empty text*

```text
(gdb) x/i $rip
=> 0x7ff711391487 <Dive.Dive_Up>:    lea    r8,[rip+0x1b8a]        # 0x7ff711393018 <Text_Empty>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                   * r8  0x7ff711393018     140699122610200      * rip    0x7ff71139148e     <Dive.Dive_Up+7>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000004
0x5ffdb0:    0x00007ff711393018    0x0000000000000001
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff711393018` goes into `r8`. This is the address of `Text_Empty`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x7ff711393018`. `rip` was `0x7ff711391487` and is now `0x7ff71139148e`. The instruction is 7 bytes long (`4c 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 76, line 66: `mov r9d, ebx`

*load n*

```text
(gdb) x/i $rip
=> 0x7ff71139148e <Dive.Dive_Up+7>:    mov    r9d,ebx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ff711393018     140699122610200      * rip    0x7ff711391491     <Dive.Dive_Up+10>
  rbx 0x1                1                    * r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000004
0x5ffdb0:    0x00007ff711393018    0x0000000000000001
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r9d`. The number is `1`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x1`. `rip` was `0x7ff71139148e` and is now `0x7ff711391491`. The instruction is 3 bytes long (`41 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 76, line 67: `mov edx, r12d`

*load the number of spaces*

```text
(gdb) x/i $rip
=> 0x7ff711391491 <Dive.Dive_Up+10>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ff711393018     140699122610200      * rip    0x7ff711391494     <Dive.Dive_Up+13>
  rbx 0x1                1                      r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
* rdx 0x4                4                      r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000004
0x5ffdb0:    0x00007ff711393018    0x0000000000000001
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `4`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x4`. `rip` was `0x7ff711391491` and is now `0x7ff711391494`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 76, line 68: `lea rcx, [Text_Up]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff711391494 <Dive.Dive_Up+13>:    lea    rcx,[rip+0x1b71]        # 0x7ff71139300c <Text_Up>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ff711393018     140699122610200      * rip    0x7ff71139149b     <Dive.Dive_Up+20>
  rbx 0x1                1                      r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff71139300c     140699122610188        r10 0x5ff9bf           6289855                cs     0x33               51
  rdx 0x4                4                      r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000004
0x5ffdb0:    0x00007ff711393018    0x0000000000000001
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff71139300c` goes into `rcx`. This is the address of `Text_Up`.
- **Registers:**  `rcx` was `0x5ffcf0` and is now `0x7ff71139300c`. `rip` was `0x7ff711391494` and is now `0x7ff71139149b`. The instruction is 7 bytes long (`48 8d 0d 71 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 76, line 69: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff71139149b <Dive.Dive_Up+20>:    call   0x7ff711392620 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xb                11                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914a0     <Dive.Dive_Pop_Regi…
  rbx 0x1                1                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffda0           0x5ffda0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffda0:    0x00000000005ffde8    0x0000000000000004
0x5ffdb0:    0x00007ff711393018    0x0000000000000001
0x5ffdc0:    0x0000000000000002    0x0000000000000002
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff71139300c` and is now `0x5ffcf0`. `rdx` was `0x4` and is now `0x10000`. `r8` was `0x7ff711393018` and is now `0x7ffffffffffffffc`. `r9` was `0x1` and is now `0x2042`. `rip` was `0x7ff71139149b` and is now `0x7ff7113914a0`. The instruction is 5 bytes long (`e8 80 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 76, line 71: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7113914a0 <Dive.Dive_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914a4     <Dive.Dive_Pop_Regi…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x0000000000000002    0x0000000000000002
0x5ffdd8:    0x00007ff711391487    0x00000000005ffe28
0x5ffde8:    0x0000000000000002    0x00007ff711393018
0x5ffdf8:    0x0000000000000002    0x0000000000000003
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `rsp` held 6290848 (in hex `0x5ffda0`). The processor calculates 6290848 + 40 = 6290888 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffda0` and is now `0x5ffdc8`. `rip` was `0x7ff7113914a0` and is now `0x7ff7113914a4`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 53 of 76, line 72: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7113914a4 <Dive.Dive_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914a6     <Dive.Dive_Pop_Regi…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd0           0x5ffdd0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000002    0x00007ff711391487
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `2`. Then `rsp` becomes 8 larger: `0x5ffdc8` becomes `0x5ffdd0`.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffdd0`. `r12` was `0x4` and is now `0x2`. `rip` was `0x7ff7113914a4` and is now `0x7ff7113914a6`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdc8`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 54 of 76, line 73: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7113914a6 <Dive.Dive_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914a7     <Dive.Dive_Pop_Regi…
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd8           0x5ffdd8               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd8:    0x00007ff711391487    0x00000000005ffe28
0x5ffde8:    0x0000000000000002    0x00007ff711393018
0x5ffdf8:    0x0000000000000002    0x0000000000000003
0x5ffe08:    0x0000000000000000    0x0000000000000003
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `2`. Then `rsp` becomes 8 larger: `0x5ffdd0` becomes `0x5ffdd8`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rsp` was `0x5ffdd0` and is now `0x5ffdd8`. `rip` was `0x7ff7113914a6` and is now `0x7ff7113914a7`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdd0`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 55 of 76, line 74: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7113914a7 <Dive.Dive_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391487     <Dive.Dive_Up>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff711391487`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdd8` and is now `0x5ffde0`. `rip` was `0x7ff7113914a7` and is now `0x7ff711391487`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdd8`. There stood `87 14 39 11 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 56 of 76, line 65: `lea r8, [Text_Empty]`

*load address of the empty text*

```text
(gdb) x/i $rip
=> 0x7ff711391487 <Dive.Dive_Up>:    lea    r8,[rip+0x1b8a]        # 0x7ff711393018 <Text_Empty>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                   * r8  0x7ff711393018     140699122610200      * rip    0x7ff71139148e     <Dive.Dive_Up+7>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff711393018` goes into `r8`. This is the address of `Text_Empty`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x7ff711393018`. `rip` was `0x7ff711391487` and is now `0x7ff71139148e`. The instruction is 7 bytes long (`4c 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 76, line 66: `mov r9d, ebx`

*load n*

```text
(gdb) x/i $rip
=> 0x7ff71139148e <Dive.Dive_Up+7>:    mov    r9d,ebx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ff711393018     140699122610200      * rip    0x7ff711391491     <Dive.Dive_Up+10>
  rbx 0x2                2                    * r9  0x2                2                      eflags 0x202              [ IF ]
  rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r9d`. The number is `2`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x2`. `rip` was `0x7ff71139148e` and is now `0x7ff711391491`. The instruction is 3 bytes long (`41 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 76, line 67: `mov edx, r12d`

*load the number of spaces*

```text
(gdb) x/i $rip
=> 0x7ff711391491 <Dive.Dive_Up+10>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ff711393018     140699122610200      * rip    0x7ff711391494     <Dive.Dive_Up+13>
  rbx 0x2                2                      r9  0x2                2                      eflags 0x202              [ IF ]
  rcx 0x5ffcf0           6290672                r10 0x5ff9bf           6289855                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `2`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff711391491` and is now `0x7ff711391494`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 76, line 68: `lea rcx, [Text_Up]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff711391494 <Dive.Dive_Up+13>:    lea    rcx,[rip+0x1b71]        # 0x7ff71139300c <Text_Up>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r8  0x7ff711393018     140699122610200      * rip    0x7ff71139149b     <Dive.Dive_Up+20>
  rbx 0x2                2                      r9  0x2                2                      eflags 0x202              [ IF ]
* rcx 0x7ff71139300c     140699122610188        r10 0x5ff9bf           6289855                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffbf0           6290416                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff71139300c` goes into `rcx`. This is the address of `Text_Up`.
- **Registers:**  `rcx` was `0x5ffcf0` and is now `0x7ff71139300c`. `rip` was `0x7ff711391494` and is now `0x7ff71139149b`. The instruction is 7 bytes long (`48 8d 0d 71 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 76, line 69: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff71139149b <Dive.Dive_Up+20>:    call   0x7ff711392620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x9                9                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914a0     <Dive.Dive_Pop_Regi…
  rbx 0x2                2                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd30           6290736              * r10 0x5ff9ff           6289919                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe28    0x0000000000000002
0x5ffdf0:    0x00007ff711393018    0x0000000000000002
0x5ffe00:    0x0000000000000003    0x0000000000000000
0x5ffe10:    0x0000000000000003    0x00007ff711391487
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xb` and is now `0x9`. `rcx` was `0x7ff71139300c` and is now `0x5ffd30`. `rdx` was `0x2` and is now `0x10000`. `r8` was `0x7ff711393018` and is now `0x7ffffffffffffffc`. `r9` was `0x2` and is now `0x2042`. `r10` was `0x5ff9bf` and is now `0x5ff9ff`. `r11` was `0x5ffbf0` and is now `0x5ffc30`. `rip` was `0x7ff71139149b` and is now `0x7ff7113914a0`. The instruction is 5 bytes long (`e8 80 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 76, line 71: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7113914a0 <Dive.Dive_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914a4     <Dive.Dive_Pop_Regi…
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe08           0x5ffe08               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe08:    0x0000000000000000    0x0000000000000003
0x5ffe18:    0x00007ff711391487    0x00000000005ffe90
0x5ffe28:    0x0000000000000000    0x00007ff711393018
0x5ffe38:    0x0000000000000003    0x000000000000003e
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `rsp` held 6290912 (in hex `0x5ffde0`). The processor calculates 6290912 + 40 = 6290952 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffde0` and is now `0x5ffe08`. `rip` was `0x7ff7113914a0` and is now `0x7ff7113914a4`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 62 of 76, line 72: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7113914a4 <Dive.Dive_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914a6     <Dive.Dive_Pop_Regi…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x0000000000000003    0x00007ff711391487
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0`. Then `rsp` becomes 8 larger: `0x5ffe08` becomes `0x5ffe10`.
- **Registers:**  `rsp` was `0x5ffe08` and is now `0x5ffe10`. `r12` was `0x2` and is now `0x0`. `rip` was `0x7ff7113914a4` and is now `0x7ff7113914a6`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe08`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 76, line 73: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7113914a6 <Dive.Dive_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914a7     <Dive.Dive_Pop_Regi…
* rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe18           0x5ffe18               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x00007ff711391487    0x00000000005ffe90
0x5ffe28:    0x0000000000000000    0x00007ff711393018
0x5ffe38:    0x0000000000000003    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x00007ff711397040
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `3`. Then `rsp` becomes 8 larger: `0x5ffe10` becomes `0x5ffe18`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rsp` was `0x5ffe10` and is now `0x5ffe18`. `rip` was `0x7ff7113914a6` and is now `0x7ff7113914a7`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe10`. There stood `03 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 64 of 76, line 74: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7113914a7 <Dive.Dive_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff711391487     <Dive.Dive_Up>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff711391487`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe18` and is now `0x5ffe20`. `rip` was `0x7ff7113914a7` and is now `0x7ff711391487`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe18`. There stood `87 14 39 11 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 65 of 76, line 65: `lea r8, [Text_Empty]`

*load address of the empty text*

```text
(gdb) x/i $rip
=> 0x7ff711391487 <Dive.Dive_Up>:    lea    r8,[rip+0x1b8a]        # 0x7ff711393018 <Text_Empty>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                    * r8  0x7ff711393018     140699122610200      * rip    0x7ff71139148e     <Dive.Dive_Up+7>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff711393018` goes into `r8`. This is the address of `Text_Empty`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x7ff711393018`. `rip` was `0x7ff711391487` and is now `0x7ff71139148e`. The instruction is 7 bytes long (`4c 8d 05 8a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 76, line 66: `mov r9d, ebx`

*load n*

```text
(gdb) x/i $rip
=> 0x7ff71139148e <Dive.Dive_Up+7>:    mov    r9d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ff711393018     140699122610200      * rip    0x7ff711391491     <Dive.Dive_Up+10>
  rbx 0x3                3                    * r9  0x3                3                      eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r9d`. The number is `3`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x3`. `rip` was `0x7ff71139148e` and is now `0x7ff711391491`. The instruction is 3 bytes long (`41 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 76, line 67: `mov edx, r12d`

*load the number of spaces*

```text
(gdb) x/i $rip
=> 0x7ff711391491 <Dive.Dive_Up+10>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ff711393018     140699122610200      * rip    0x7ff711391494     <Dive.Dive_Up+13>
  rbx 0x3                3                      r9  0x3                3                      eflags 0x202              [ IF ]
  rcx 0x5ffd30           6290736                r10 0x5ff9ff           6289919                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff711391491` and is now `0x7ff711391494`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 76, line 68: `lea rcx, [Text_Up]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff711391494 <Dive.Dive_Up+13>:    lea    rcx,[rip+0x1b71]        # 0x7ff71139300c <Text_Up>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7ff711393018     140699122610200      * rip    0x7ff71139149b     <Dive.Dive_Up+20>
  rbx 0x3                3                      r9  0x3                3                      eflags 0x202              [ IF ]
* rcx 0x7ff71139300c     140699122610188        r10 0x5ff9ff           6289919                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc30           6290480                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff71139300c` goes into `rcx`. This is the address of `Text_Up`.
- **Registers:**  `rcx` was `0x5ffd30` and is now `0x7ff71139300c`. `rip` was `0x7ff711391494` and is now `0x7ff71139149b`. The instruction is 7 bytes long (`48 8d 0d 71 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 76, line 69: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff71139149b <Dive.Dive_Up+20>:    call   0x7ff711392620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914a0     <Dive.Dive_Pop_Regi…
  rbx 0x3                3                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3f           6289983                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000000
0x5ffe30:    0x00007ff711393018    0x0000000000000003
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x9` and is now `0x7`. `rcx` was `0x7ff71139300c` and is now `0x5ffd70`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x7ff711393018` and is now `0x7ffffffffffffffc`. `r9` was `0x3` and is now `0x2042`. `r10` was `0x5ff9ff` and is now `0x5ffa3f`. `r11` was `0x5ffc30` and is now `0x5ffc70`. `rip` was `0x7ff71139149b` and is now `0x7ff7113914a0`. The instruction is 5 bytes long (`e8 80 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 70 of 76, line 71: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7113914a0 <Dive.Dive_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914a4     <Dive.Dive_Pop_Regi…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff711397040
0x5ffe58:    0x00007ff7113914bb    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff711397040    0x0000000000000001
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff7113914a0` and is now `0x7ff7113914a4`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 71 of 76, line 72: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7113914a4 <Dive.Dive_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914a6     <Dive.Dive_Pop_Regi…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff711397040    0x00007ff7113914bb
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff711397040
0x5ffe80:    0x0000000000000001    0x00007ff7113910c9
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff7113914a4` and is now `0x7ff7113914a6`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 72 of 76, line 73: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7113914a6 <Dive.Dive_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914a7     <Dive.Dive_Pop_Regi…
* rbx 0x7ff711397040     140699122626624        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7113914bb    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff711397040    0x0000000000000001
0x5ffe88:    0x00007ff7113910c9    0x00007ff700000002
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff711397040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x3` and is now `0x7ff711397040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff7113914a6` and is now `0x7ff7113914a7`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 39 11 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 73 of 76, line 74: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7113914a7 <Dive.Dive_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914bb     <main.main_Pop_Regi…
  rbx 0x7ff711397040     140699122626624        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff711397040
0x5ffe80:    0x0000000000000001    0x00007ff7113910c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7113914bb`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7113914a7` and is now `0x7ff7113914bb`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `bb 14 39 11 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 74 of 76, line 91: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7113914bb <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914bd     <main.main_Pop_Regi…
  rbx 0x7ff711397040     140699122626624        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff711397040
0x5ffe80:    0x0000000000000001    0x00007ff7113910c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `7`.
- **Registers:**  `rax` was `0x7` and is now `0x0`. `rip` was `0x7ff7113914bb` and is now `0x7ff7113914bd`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 76, line 92: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7113914bd <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113914c1     <main.main_Pop_Regi…
  rbx 0x7ff711397040     140699122626624        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7113910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7113914d0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff7113914bd` and is now `0x7ff7113914c1`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 76 of 76, line 93: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7113914c1 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7113910c9     <__tmainCRTStartup+…
  rbx 0x7ff711397040     140699122626624        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3f           6289983                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6adef0           7003888                es     0x2b               43
  rbp 0x7ff711397048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6ade70           7003760                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7113914d0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/25xb 0x7ff711393000
0x7ff711393000 <__data_start__>:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x7ff711393008 <__data_start__+8>:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x7ff711393010 <Text_Up+4>:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x7ff711393018 <Text_Empty>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7113910c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7113914c1` and is now `0x7ff7113910c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 39 11 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `factorial.asm`: the source code

```nasm
;
; FILE: factorial.asm
;
; DESCRIPTION:
; A function that calls itself.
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
  db        "%d! = %d", 10, 0                                   ; line for one result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies all numbers from 1 to n.
;
; @details It calls itself with n - 1 until n is 1.
;
; @param   ecx  n
; @retval  eax  the product
;
Factorial:
.Factorial_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep n
  mov       eax, 1                                              ; the answer for 1
  cmp       ebx, 1                                              ; is it the smallest case?
  jle       .Factorial_Pop_Registers                            ; yes, return at once
.Factorial_Smaller:
  lea       ecx, [rbx-1]                                        ; load n - 1
  call      Factorial                                           ; solve the smaller task
  imul      eax, ebx                                            ; multiply its answer by n
.Factorial_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first six factorials.
;
; @details ebx counts from 1 to 6.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  mov       ecx, ebx                                            ; load the number
  call      Factorial                                           ; calculate
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the number
  mov       r8d, eax                                            ; load the result
  call      printf                                              ; show it
  inc       ebx                                                 ; count
  cmp       ebx, 6                                              ; compare with the last one
  jle       .main_Next                                          ; repeat for all six
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                       | **What it does**                                             |
| -------- | ------------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`                  | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                  | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                        | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "%d! = %d", 10, 0`         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `Factorial:`                   | The function `Factorial` begins here. What it does: Multiplies all numbers from 1 to n. |
| 41       | `.Factorial_Push_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Factorial_Push_Registers`. |
| 42       | `push rbx`                     | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 43       | `sub rsp, 32`                  | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 44       | `mov ebx, ecx`                 | It copies the number in `ecx` into `ebx`. `ecx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 45       | `mov eax, 1`                   | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 46       | `cmp ebx, 1`                   | It compares the number in `ebx` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 47       | `jle .Factorial_Pop_Registers` | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.Factorial_Pop_Registers`. If no, it simply goes on with the next line. |
| 48       | `.Factorial_Smaller:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Factorial_Smaller`. |
| 49       | `lea ecx, [rbx-1]`             | It works out the address in `rbx` minus 1 and puts this address into `ecx`. It only calculates: it does not read the memory. No flag changes. |
| 50       | `call Factorial`               | It calls the function `Factorial`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Factorial`. When `Factorial` is done, its `ret` comes back to the next line. What `Factorial` does: Multiplies all numbers from 1 to n. |
| 51       | `imul eax, ebx`                | It multiplies `eax` by the number in `ebx`. The product stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 52       | `.Factorial_Pop_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Factorial_Pop_Registers`. |
| 53       | `add rsp, 32`                  | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 54       | `pop rbx`                      | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 55       | `ret`                          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 65       | `main:`                        | The function `main` begins here. What it does: Shows the first six factorials. |
| 66       | `.main_Push_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 67       | `push rbx`                     | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 68       | `sub rsp, 32`                  | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 69       | `mov ebx, 1`                   | It puts the number 1 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 70       | `.main_Next:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 71       | `mov ecx, ebx`                 | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 72       | `call Factorial`               | It calls the function `Factorial`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Factorial`. When `Factorial` is done, its `ret` comes back to the next line. What `Factorial` does: Multiplies all numbers from 1 to n. |
| 73       | `lea rcx, [Text]`              | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `mov edx, ebx`                 | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 75       | `mov r8d, eax`                 | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 76       | `call printf`                  | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 77       | `inc ebx`                      | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 78       | `cmp ebx, 6`                   | It compares the number in `ebx` (4 bytes) with the number 6. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 79       | `jle .main_Next`               | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 80       | `.main_Pop_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 81       | `xor eax, eax`                 | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 82       | `add rsp, 32`                  | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 83       | `pop rbx`                      | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 84       | `ret`                          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `factorial` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK042
PS> nasm -f win64 factorial.asm
PS> gcc factorial.obj -o factorial.exe
PS> gdb -q .\factorial.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6d9ff1472 in main ()
(gdb) x/i $rip
=> 0x7ff6d9ff1472 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 42 factorial
```

#### Step 1 of 295, line 67: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1472 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d9ff7170     140698196078960        r8  0x7171f0           7434736              * rip    0x7ff6d9ff1473     <main+1>
  rbx 0x7ff6d9ff7040     140698196078656        r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6d9ff14b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6d9ff7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6d9ff1472` and is now `0x7ff6d9ff1473`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 ff d9 f6 7f 00 00`. As a number that is `0x7ff6d9ff7040`.

#### Step 2 of 295, line 68: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1473 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d9ff7170     140698196078960        r8  0x7171f0           7434736              * rip    0x7ff6d9ff1477     <main+5>
  rbx 0x7ff6d9ff7040     140698196078656        r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9ff7040
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff6d9ff1473` and is now `0x7ff6d9ff1477`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 295, line 69: `mov ebx, 1`

*begin with 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1477 <main+5>:    mov    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d9ff7170     140698196078960        r8  0x7171f0           7434736              * rip    0x7ff6d9ff147c     <main.main_Next>
* rbx 0x1                1                      r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9ff7040
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It puts the number `1` into `ebx`. That fills 4 bytes. Before, `ebx` held `0xd9ff7040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff6d9ff7040` and is now `0x1`. `rip` was `0x7ff6d9ff1477` and is now `0x7ff6d9ff147c`. The instruction is 5 bytes long (`bb 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 295, line 71: `mov ecx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff147c <main.main_Next>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d9ff7170     140698196078960        r8  0x7171f0           7434736              * rip    0x7ff6d9ff147e     <main.main_Next+2>
  rbx 0x1                1                      r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9ff7040
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6d9ff147c` and is now `0x7ff6d9ff147e`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 295, line 72: `call Factorial`

*calculate*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff147e <main.main_Next+2>:    call   0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d9ff7170     140698196078960        r8  0x7171f0           7434736              * rip    0x7ff6d9ff1450     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6d9ff1483    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6d9ff7040    0x00007ff6d9ff7040
0x5ffe88:    0x00007ff6d9ff10c9    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6d9ff1483`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6d9ff147e` and is now `0x7ff6d9ff1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `83 14 ff d9 f6 7f 00 00`. As a number that is `0x7ff6d9ff1483`.

#### Step 6 of 295, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d9ff7170     140698196078960        r8  0x7171f0           7434736              * rip    0x7ff6d9ff1451     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000001    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9ff7040
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff6d9ff1450` and is now `0x7ff6d9ff1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 7 of 295, line 43: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1451 <Factorial.Factorial_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d9ff7170     140698196078960        r8  0x7171f0           7434736              * rip    0x7ff6d9ff1455     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000042    0x00007ffd15f29327
0x5ffe50:    0x0000000000000001    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff6d9ff1451` and is now `0x7ff6d9ff1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 295, line 44: `mov ebx, ecx`

*keep n*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1455 <Factorial.Factorial_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d9ff7170     140698196078960        r8  0x7171f0           7434736              * rip    0x7ff6d9ff1457     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000042    0x00007ffd15f29327
0x5ffe50:    0x0000000000000001    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6d9ff1455` and is now `0x7ff6d9ff1457`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 295, line 45: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1457 <Factorial.Factorial_Push_Registers+7>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7171f0           7434736              * rip    0x7ff6d9ff145c     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000042    0x00007ffd15f29327
0x5ffe50:    0x0000000000000001    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0xd9ff7170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6d9ff7170` and is now `0x1`. `rip` was `0x7ff6d9ff1457` and is now `0x7ff6d9ff145c`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 295, line 46: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145c <Factorial.Factorial_Push_Registers+12>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7171f0           7434736              * rip    0x7ff6d9ff145f     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x713738           7419704              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000042    0x00007ffd15f29327
0x5ffe50:    0x0000000000000001    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d9ff145c` and is now `0x7ff6d9ff145f`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 295, line 47: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145f <Factorial.Factorial_Push_Registers+15>:    jle    0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7171f0           7434736              * rip    0x7ff6d9ff146c     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x713738           7419704                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000042    0x00007ffd15f29327
0x5ffe50:    0x0000000000000001    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Factorial_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6d9ff145f` and is now `0x7ff6d9ff146c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 295, line 53: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7171f0           7434736              * rip    0x7ff6d9ff1470     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x713738           7419704              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000001    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9ff7040
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 32 = 6291024 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe50`. `rip` was `0x7ff6d9ff146c` and is now `0x7ff6d9ff1470`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 13 of 295, line 54: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1470 <Factorial.Factorial_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7171f0           7434736              * rip    0x7ff6d9ff1471     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6d9ff1483    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6d9ff7040    0x00007ff6d9ff7040
0x5ffe88:    0x00007ff6d9ff10c9    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `1`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6d9ff1470` and is now `0x7ff6d9ff1471`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 14 of 295, line 55: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1471 <Factorial.Factorial_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7171f0           7434736              * rip    0x7ff6d9ff1483     <main.main_Next+7>
  rbx 0x1                1                      r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9ff7040
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6d9ff1483`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6d9ff1471` and is now `0x7ff6d9ff1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `83 14 ff d9 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 15 of 295, line 73: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1483 <main.main_Next+7>:    lea    rcx,[rip+0x1b76]        # 0x7ff6d9ff3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7171f0           7434736              * rip    0x7ff6d9ff148a     <main.main_Next+14>
  rbx 0x1                1                      r9  0x713738           7419704                eflags 0x206              [ PF IF ]
* rcx 0x7ff6d9ff3000     140698196062208        r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x70df10           7397136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9ff7040
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d9ff3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6d9ff3000`. `rip` was `0x7ff6d9ff1483` and is now `0x7ff6d9ff148a`. The instruction is 7 bytes long (`48 8d 0d 76 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 295, line 74: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff148a <main.main_Next+14>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7171f0           7434736              * rip    0x7ff6d9ff148c     <main.main_Next+16>
  rbx 0x1                1                      r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x7ff6d9ff3000     140698196062208        r10 0xf12c7ffca891     265173428119697        cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9ff7040
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `1`. Before, `edx` held `0x70df10`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x70df10` and is now `0x1`. `rip` was `0x7ff6d9ff148a` and is now `0x7ff6d9ff148c`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 295, line 75: `mov r8d, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff148c <main.main_Next+16>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x1                1                    * rip    0x7ff6d9ff148f     <main.main_Next+19>
  rbx 0x1                1                      r9  0x713738           7419704                eflags 0x206              [ PF IF ]
  rcx 0x7ff6d9ff3000     140698196062208        r10 0xf12c7ffca891     265173428119697        cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d9ff7040
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `1`. Before, `r8d` held `0x7171f0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7171f0` and is now `0x1`. `rip` was `0x7ff6d9ff148c` and is now `0x7ff6d9ff148f`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 295, line 76: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff148f <main.main_Next+19>:    call   0x7ff6d9ff2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1494     <main.main_Next+24>
  rbx 0x1                1                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000001    0x0000000000713738
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x7`. `rcx` was `0x7ff6d9ff3000` and is now `0x5ffdb0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0x713738` and is now `0x2042`. `r10` was `0xf12c7ffca891` and is now `0x5ffa7f`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff6d9ff148f` and is now `0x7ff6d9ff1494`. The instruction is 5 bytes long (`e8 6c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 295, line 77: `inc ebx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1494 <main.main_Next+24>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1496     <main.main_Next+26>
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000001    0x0000000000713738
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff6d9ff1494` and is now `0x7ff6d9ff1496`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 295, line 78: `cmp ebx, 6`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1496 <main.main_Next+26>:    cmp    ebx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1499     <main.main_Next+29>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000001    0x0000000000713738
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `6`. Secretly it subtracts: 2 − 6 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d9ff1496` and is now `0x7ff6d9ff1499`. The instruction is 3 bytes long (`83 fb 06`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 295, line 79: `jle .main_Next`

*repeat for all six*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1499 <main.main_Next+29>:    jle    0x7ff6d9ff147c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff147c     <main.main_Next>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000001    0x0000000000713738
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6d9ff1499` and is now `0x7ff6d9ff147c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 295, line 71: `mov ecx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff147c <main.main_Next>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff147e     <main.main_Next+2>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000001    0x0000000000713738
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `2`. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x2`. `rip` was `0x7ff6d9ff147c` and is now `0x7ff6d9ff147e`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 295, line 72: `call Factorial`

*calculate*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff147e <main.main_Next+2>:    call   0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1450     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6d9ff1483    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000001    0x0000000000000001
0x5ffe78:    0x0000000000713738    0x00007ff6d9ff7040
0x5ffe88:    0x00007ff6d9ff10c9    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6d9ff1483`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6d9ff147e` and is now `0x7ff6d9ff1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `83 14 ff d9 f6 7f 00 00`. As a number that is `0x7ff6d9ff1483`.

#### Step 24 of 295, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1451     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000002    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000001    0x0000000000713738
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff6d9ff1450` and is now `0x7ff6d9ff1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 25 of 295, line 43: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1451 <Factorial.Factorial_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1455     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff6d9ff1451` and is now `0x7ff6d9ff1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 26 of 295, line 44: `mov ebx, ecx`

*keep n*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1455 <Factorial.Factorial_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1457     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `2`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6d9ff1455` and is now `0x7ff6d9ff1457`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 295, line 45: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1457 <Factorial.Factorial_Push_Registers+7>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145c     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `7`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7` and is now `0x1`. `rip` was `0x7ff6d9ff1457` and is now `0x7ff6d9ff145c`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 295, line 46: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145c <Factorial.Factorial_Push_Registers+12>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145f     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `1`. Secretly it subtracts: 2 − 1 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d9ff145c` and is now `0x7ff6d9ff145f`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 295, line 47: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145f <Factorial.Factorial_Push_Registers+15>:    jle    0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1461     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6d9ff145f` and is now `0x7ff6d9ff1461`. The instruction is 2 bytes long (`7e 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 295, line 49: `lea ecx, [rbx-1]`

*load n - 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1461 <Factorial.Factorial_Smaller>:    lea    ecx,[rbx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1464     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `2`. The result `1` goes into `ecx`.
- **Registers:**  `rcx` was `0x2` and is now `0x1`. `rip` was `0x7ff6d9ff1461` and is now `0x7ff6d9ff1464`. The instruction is 3 bytes long (`8d 4b ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 295, line 50: `call Factorial`

*solve the smaller task*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1464 <Factorial.Factorial_Smaller+3>:    call   0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1450     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff6d9ff1469    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe68    0x0000000000000001
0x5ffe48:    0x0000000000000001    0x0000000000000002
0x5ffe58:    0x00007ff6d9ff1483    0x00007ffd15fe9e20
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6d9ff1469`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe28`. `rip` was `0x7ff6d9ff1464` and is now `0x7ff6d9ff1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe28`, holds `69 14 ff d9 f6 7f 00 00`. As a number that is `0x7ff6d9ff1469`.

#### Step 32 of 295, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1451     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6d9ff1483
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe28` becomes `0x5ffe20`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe20`. `rip` was `0x7ff6d9ff1450` and is now `0x7ff6d9ff1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe20`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 33 of 295, line 43: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1451 <Factorial.Factorial_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1455     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 − 32 = 6290944 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe00`. `rip` was `0x7ff6d9ff1451` and is now `0x7ff6d9ff1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 34 of 295, line 44: `mov ebx, ecx`

*keep n*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1455 <Factorial.Factorial_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1457     <Factorial.Factoria…
* rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `1`. Before, `ebx` held `2`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x2` and is now `0x1`. `rip` was `0x7ff6d9ff1455` and is now `0x7ff6d9ff1457`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 295, line 45: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1457 <Factorial.Factorial_Push_Registers+7>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145c     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6d9ff1457` and is now `0x7ff6d9ff145c`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 295, line 46: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145c <Factorial.Factorial_Push_Registers+12>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145f     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d9ff145c` and is now `0x7ff6d9ff145f`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 295, line 47: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145f <Factorial.Factorial_Push_Registers+15>:    jle    0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff146c     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Factorial_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6d9ff145f` and is now `0x7ff6d9ff146c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 295, line 53: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1470     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6d9ff1483
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290944 (in hex `0x5ffe00`). The processor calculates 6290944 + 32 = 6290976 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe20`. `rip` was `0x7ff6d9ff146c` and is now `0x7ff6d9ff1470`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 39 of 295, line 54: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1470 <Factorial.Factorial_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1471     <Factorial.Factoria…
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff6d9ff1469    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe68    0x0000000000000001
0x5ffe48:    0x0000000000000001    0x0000000000000002
0x5ffe58:    0x00007ff6d9ff1483    0x00007ffd15fe9e20
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `2`. Then `rsp` becomes 8 larger: `0x5ffe20` becomes `0x5ffe28`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rsp` was `0x5ffe20` and is now `0x5ffe28`. `rip` was `0x7ff6d9ff1470` and is now `0x7ff6d9ff1471`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe20`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 40 of 295, line 55: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1471 <Factorial.Factorial_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1469     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6d9ff1469`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe30`. `rip` was `0x7ff6d9ff1471` and is now `0x7ff6d9ff1469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe28`. There stood `69 14 ff d9 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 41 of 295, line 51: `imul eax, ebx`

*multiply its answer by n*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1469 <Factorial.Factorial_Smaller+8>:    imul   eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff146c     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000001    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It multiplies with a sign: 1 × 2 = 2. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x2`. `rip` was `0x7ff6d9ff1469` and is now `0x7ff6d9ff146c`. The instruction is 3 bytes long (`0f af c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 295, line 53: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1470     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000002    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000001    0x0000000000713738
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 32 = 6291024 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe50`. `rip` was `0x7ff6d9ff146c` and is now `0x7ff6d9ff1470`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 43 of 295, line 54: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1470 <Factorial.Factorial_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1471     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6d9ff1483    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000001    0x0000000000000001
0x5ffe78:    0x0000000000713738    0x00007ff6d9ff7040
0x5ffe88:    0x00007ff6d9ff10c9    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `2`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6d9ff1470` and is now `0x7ff6d9ff1471`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 295, line 55: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1471 <Factorial.Factorial_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1483     <main.main_Next+7>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000001    0x0000000000713738
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6d9ff1483`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6d9ff1471` and is now `0x7ff6d9ff1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `83 14 ff d9 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 295, line 73: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1483 <main.main_Next+7>:    lea    rcx,[rip+0x1b76]        # 0x7ff6d9ff3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff148a     <main.main_Next+14>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff6d9ff3000     140698196062208        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000001    0x0000000000713738
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d9ff3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6d9ff3000`. `rip` was `0x7ff6d9ff1483` and is now `0x7ff6d9ff148a`. The instruction is 7 bytes long (`48 8d 0d 76 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 295, line 74: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff148a <main.main_Next+14>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff148c     <main.main_Next+16>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6d9ff3000     140698196062208        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000001    0x0000000000713738
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `2`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff6d9ff148a` and is now `0x7ff6d9ff148c`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 295, line 75: `mov r8d, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff148c <main.main_Next+16>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x2                2                    * r8  0x2                2                    * rip    0x7ff6d9ff148f     <main.main_Next+19>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6d9ff3000     140698196062208        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000001    0x0000000000713738
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `2`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2`. `rip` was `0x7ff6d9ff148c` and is now `0x7ff6d9ff148f`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 295, line 76: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff148f <main.main_Next+19>:    call   0x7ff6d9ff2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1494     <main.main_Next+24>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2` and is now `0x7`. `rcx` was `0x7ff6d9ff3000` and is now `0x5ffdb0`. `rdx` was `0x2` and is now `0x10000`. `r8` was `0x2` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff6d9ff148f` and is now `0x7ff6d9ff1494`. The instruction is 5 bytes long (`e8 6c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 295, line 77: `inc ebx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1494 <main.main_Next+24>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1496     <main.main_Next+26>
* rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x7ff6d9ff1494` and is now `0x7ff6d9ff1496`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 295, line 78: `cmp ebx, 6`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1496 <main.main_Next+26>:    cmp    ebx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1499     <main.main_Next+29>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `6`. Secretly it subtracts: 3 − 6 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d9ff1496` and is now `0x7ff6d9ff1499`. The instruction is 3 bytes long (`83 fb 06`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 295, line 79: `jle .main_Next`

*repeat for all six*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1499 <main.main_Next+29>:    jle    0x7ff6d9ff147c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff147c     <main.main_Next>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6d9ff1499` and is now `0x7ff6d9ff147c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 295, line 71: `mov ecx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff147c <main.main_Next>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff147e     <main.main_Next+2>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `3`. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x3`. `rip` was `0x7ff6d9ff147c` and is now `0x7ff6d9ff147e`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 295, line 72: `call Factorial`

*calculate*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff147e <main.main_Next+2>:    call   0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1450     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6d9ff1483    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000002    0x0000000000000002
0x5ffe78:    0x0000000000002042    0x00007ff6d9ff7040
0x5ffe88:    0x00007ff6d9ff10c9    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6d9ff1483`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6d9ff147e` and is now `0x7ff6d9ff1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `83 14 ff d9 f6 7f 00 00`. As a number that is `0x7ff6d9ff1483`.

#### Step 54 of 295, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1451     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000003    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `3` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff6d9ff1450` and is now `0x7ff6d9ff1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `03 00 00 00 00 00 00 00`. As a number that is `3`.

#### Step 55 of 295, line 43: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1451 <Factorial.Factorial_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1455     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff6d9ff1451` and is now `0x7ff6d9ff1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 56 of 295, line 44: `mov ebx, ecx`

*keep n*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1455 <Factorial.Factorial_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1457     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `3`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6d9ff1455` and is now `0x7ff6d9ff1457`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 295, line 45: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1457 <Factorial.Factorial_Push_Registers+7>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145c     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `7`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7` and is now `0x1`. `rip` was `0x7ff6d9ff1457` and is now `0x7ff6d9ff145c`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 295, line 46: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145c <Factorial.Factorial_Push_Registers+12>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145f     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `1`. Secretly it subtracts: 3 − 1 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d9ff145c` and is now `0x7ff6d9ff145f`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 295, line 47: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145f <Factorial.Factorial_Push_Registers+15>:    jle    0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1461     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6d9ff145f` and is now `0x7ff6d9ff1461`. The instruction is 2 bytes long (`7e 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 295, line 49: `lea ecx, [rbx-1]`

*load n - 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1461 <Factorial.Factorial_Smaller>:    lea    ecx,[rbx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1464     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `3`. The result `2` goes into `ecx`.
- **Registers:**  `rcx` was `0x3` and is now `0x2`. `rip` was `0x7ff6d9ff1461` and is now `0x7ff6d9ff1464`. The instruction is 3 bytes long (`8d 4b ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 295, line 50: `call Factorial`

*solve the smaller task*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1464 <Factorial.Factorial_Smaller+3>:    call   0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1450     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff6d9ff1469    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe68    0x0000000000000002
0x5ffe48:    0x0000000000000001    0x0000000000000003
0x5ffe58:    0x00007ff6d9ff1483    0x00007ffd15fe9e20
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6d9ff1469`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe28`. `rip` was `0x7ff6d9ff1464` and is now `0x7ff6d9ff1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe28`, holds `69 14 ff d9 f6 7f 00 00`. As a number that is `0x7ff6d9ff1469`.

#### Step 62 of 295, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1451     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000003    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6d9ff1483
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe28` becomes `0x5ffe20`. Then the number `3` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe20`. `rip` was `0x7ff6d9ff1450` and is now `0x7ff6d9ff1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe20`, holds `03 00 00 00 00 00 00 00`. As a number that is `3`.

#### Step 63 of 295, line 43: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1451 <Factorial.Factorial_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1455     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000003    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 − 32 = 6290944 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe00`. `rip` was `0x7ff6d9ff1451` and is now `0x7ff6d9ff1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 64 of 295, line 44: `mov ebx, ecx`

*keep n*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1455 <Factorial.Factorial_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1457     <Factorial.Factoria…
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000003    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `2`. Before, `ebx` held `3`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x3` and is now `0x2`. `rip` was `0x7ff6d9ff1455` and is now `0x7ff6d9ff1457`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 295, line 45: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1457 <Factorial.Factorial_Push_Registers+7>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145c     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000003    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6d9ff1457` and is now `0x7ff6d9ff145c`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 295, line 46: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145c <Factorial.Factorial_Push_Registers+12>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145f     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000003    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `1`. Secretly it subtracts: 2 − 1 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d9ff145c` and is now `0x7ff6d9ff145f`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 295, line 47: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145f <Factorial.Factorial_Push_Registers+15>:    jle    0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1461     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000003    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6d9ff145f` and is now `0x7ff6d9ff1461`. The instruction is 2 bytes long (`7e 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 295, line 49: `lea ecx, [rbx-1]`

*load n - 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1461 <Factorial.Factorial_Smaller>:    lea    ecx,[rbx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1464     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000003    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `2`. The result `1` goes into `ecx`.
- **Registers:**  `rcx` was `0x2` and is now `0x1`. `rip` was `0x7ff6d9ff1461` and is now `0x7ff6d9ff1464`. The instruction is 3 bytes long (`8d 4b ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 295, line 50: `call Factorial`

*solve the smaller task*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1464 <Factorial.Factorial_Smaller+3>:    call   0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1450     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff6d9ff1469    0x0000000000000000
0x5ffe08:    0x00007ffd15fe98c0    0x00007ff6d9ff7048
0x5ffe18:    0x00007ffd15eb983e    0x0000000000000003
0x5ffe28:    0x00007ff6d9ff1469    0x00007ffd15fe98c0
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6d9ff1469`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffdf8`. `rip` was `0x7ff6d9ff1464` and is now `0x7ff6d9ff1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf8`, holds `69 14 ff d9 f6 7f 00 00`. As a number that is `0x7ff6d9ff1469`.

#### Step 70 of 295, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1451     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf0           0x5ffdf0               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf0:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000003    0x00007ff6d9ff1469
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffdf8` becomes `0x5ffdf0`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffdf0`. `rip` was `0x7ff6d9ff1450` and is now `0x7ff6d9ff1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf0`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 71 of 295, line 43: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1451 <Factorial.Factorial_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1455     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd0           0x5ffdd0               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x00000000007103d0    0x00007ffd15eb9801
0x5ffde0:    0x00000000005ffe00    0x00007ffd15eb9300
0x5ffdf0:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290928 (in hex `0x5ffdf0`). The processor calculates 6290928 − 32 = 6290896 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffdf0` and is now `0x5ffdd0`. `rip` was `0x7ff6d9ff1451` and is now `0x7ff6d9ff1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 72 of 295, line 44: `mov ebx, ecx`

*keep n*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1455 <Factorial.Factorial_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1457     <Factorial.Factoria…
* rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x00000000007103d0    0x00007ffd15eb9801
0x5ffde0:    0x00000000005ffe00    0x00007ffd15eb9300
0x5ffdf0:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `1`. Before, `ebx` held `2`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x2` and is now `0x1`. `rip` was `0x7ff6d9ff1455` and is now `0x7ff6d9ff1457`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 295, line 45: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1457 <Factorial.Factorial_Push_Registers+7>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145c     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x00000000007103d0    0x00007ffd15eb9801
0x5ffde0:    0x00000000005ffe00    0x00007ffd15eb9300
0x5ffdf0:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6d9ff1457` and is now `0x7ff6d9ff145c`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 295, line 46: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145c <Factorial.Factorial_Push_Registers+12>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145f     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x00000000007103d0    0x00007ffd15eb9801
0x5ffde0:    0x00000000005ffe00    0x00007ffd15eb9300
0x5ffdf0:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d9ff145c` and is now `0x7ff6d9ff145f`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 295, line 47: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145f <Factorial.Factorial_Push_Registers+15>:    jle    0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff146c     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x00000000007103d0    0x00007ffd15eb9801
0x5ffde0:    0x00000000005ffe00    0x00007ffd15eb9300
0x5ffdf0:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Factorial_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6d9ff145f` and is now `0x7ff6d9ff146c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 295, line 53: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1470     <Factorial.Factoria…
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf0           0x5ffdf0               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf0:    0x0000000000000002    0x00007ff6d9ff1469
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000003    0x00007ff6d9ff1469
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290896 (in hex `0x5ffdd0`). The processor calculates 6290896 + 32 = 6290928 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffdd0` and is now `0x5ffdf0`. `rip` was `0x7ff6d9ff146c` and is now `0x7ff6d9ff1470`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 77 of 295, line 54: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1470 <Factorial.Factorial_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1471     <Factorial.Factoria…
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff6d9ff1469    0x0000000000000000
0x5ffe08:    0x00007ffd15fe98c0    0x00007ff6d9ff7048
0x5ffe18:    0x00007ffd15eb983e    0x0000000000000003
0x5ffe28:    0x00007ff6d9ff1469    0x00007ffd15fe98c0
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `2`. Then `rsp` becomes 8 larger: `0x5ffdf0` becomes `0x5ffdf8`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rsp` was `0x5ffdf0` and is now `0x5ffdf8`. `rip` was `0x7ff6d9ff1470` and is now `0x7ff6d9ff1471`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf0`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 78 of 295, line 55: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1471 <Factorial.Factorial_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1469     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000003    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6d9ff1469`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffe00`. `rip` was `0x7ff6d9ff1471` and is now `0x7ff6d9ff1469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf8`. There stood `69 14 ff d9 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 79 of 295, line 51: `imul eax, ebx`

*multiply its answer by n*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1469 <Factorial.Factorial_Smaller+8>:    imul   eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff146c     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000003    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It multiplies with a sign: 1 × 2 = 2. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x2`. `rip` was `0x7ff6d9ff1469` and is now `0x7ff6d9ff146c`. The instruction is 3 bytes long (`0f af c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 295, line 53: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1470     <Factorial.Factoria…
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000003    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6d9ff1483
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290944 (in hex `0x5ffe00`). The processor calculates 6290944 + 32 = 6290976 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe20`. `rip` was `0x7ff6d9ff146c` and is now `0x7ff6d9ff1470`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 81 of 295, line 54: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1470 <Factorial.Factorial_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1471     <Factorial.Factoria…
* rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff6d9ff1469    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe68    0x0000000000000002
0x5ffe48:    0x0000000000000001    0x0000000000000003
0x5ffe58:    0x00007ff6d9ff1483    0x00007ffd15fe9e20
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `3`. Then `rsp` becomes 8 larger: `0x5ffe20` becomes `0x5ffe28`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rsp` was `0x5ffe20` and is now `0x5ffe28`. `rip` was `0x7ff6d9ff1470` and is now `0x7ff6d9ff1471`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe20`. There stood `03 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 82 of 295, line 55: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1471 <Factorial.Factorial_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1469     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6d9ff1469`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe30`. `rip` was `0x7ff6d9ff1471` and is now `0x7ff6d9ff1469`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe28`. There stood `69 14 ff d9 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 83 of 295, line 51: `imul eax, ebx`

*multiply its answer by n*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1469 <Factorial.Factorial_Smaller+8>:    imul   eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff146c     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000002    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It multiplies with a sign: 2 × 3 = 6. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x6`. `rip` was `0x7ff6d9ff1469` and is now `0x7ff6d9ff146c`. The instruction is 3 bytes long (`0f af c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 295, line 53: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1470     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000003    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 32 = 6291024 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe50`. `rip` was `0x7ff6d9ff146c` and is now `0x7ff6d9ff1470`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 85 of 295, line 54: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1470 <Factorial.Factorial_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1471     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6d9ff1483    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000002    0x0000000000000002
0x5ffe78:    0x0000000000002042    0x00007ff6d9ff7040
0x5ffe88:    0x00007ff6d9ff10c9    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `3`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6d9ff1470` and is now `0x7ff6d9ff1471`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `03 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 86 of 295, line 55: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1471 <Factorial.Factorial_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1483     <main.main_Next+7>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6d9ff1483`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6d9ff1471` and is now `0x7ff6d9ff1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `83 14 ff d9 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 87 of 295, line 73: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1483 <main.main_Next+7>:    lea    rcx,[rip+0x1b76]        # 0x7ff6d9ff3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff148a     <main.main_Next+14>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff6d9ff3000     140698196062208        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d9ff3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6d9ff3000`. `rip` was `0x7ff6d9ff1483` and is now `0x7ff6d9ff148a`. The instruction is 7 bytes long (`48 8d 0d 76 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 295, line 74: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff148a <main.main_Next+14>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff148c     <main.main_Next+16>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6d9ff3000     140698196062208        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `3`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3`. `rip` was `0x7ff6d9ff148a` and is now `0x7ff6d9ff148c`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 295, line 75: `mov r8d, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff148c <main.main_Next+16>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x6                6                    * r8  0x6                6                    * rip    0x7ff6d9ff148f     <main.main_Next+19>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6d9ff3000     140698196062208        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000002    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `6`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x6`. `rip` was `0x7ff6d9ff148c` and is now `0x7ff6d9ff148f`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 295, line 76: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff148f <main.main_Next+19>:    call   0x7ff6d9ff2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1494     <main.main_Next+24>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000006    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x6` and is now `0x7`. `rcx` was `0x7ff6d9ff3000` and is now `0x5ffdb0`. `rdx` was `0x3` and is now `0x10000`. `r8` was `0x6` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff6d9ff148f` and is now `0x7ff6d9ff1494`. The instruction is 5 bytes long (`e8 6c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 295, line 77: `inc ebx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1494 <main.main_Next+24>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1496     <main.main_Next+26>
* rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000006    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x7ff6d9ff1494` and is now `0x7ff6d9ff1496`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 295, line 78: `cmp ebx, 6`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1496 <main.main_Next+26>:    cmp    ebx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1499     <main.main_Next+29>
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000006    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `6`. Secretly it subtracts: 4 − 6 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d9ff1496` and is now `0x7ff6d9ff1499`. The instruction is 3 bytes long (`83 fb 06`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 295, line 79: `jle .main_Next`

*repeat for all six*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1499 <main.main_Next+29>:    jle    0x7ff6d9ff147c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff147c     <main.main_Next>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000006    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6d9ff1499` and is now `0x7ff6d9ff147c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 295, line 71: `mov ecx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff147c <main.main_Next>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff147e     <main.main_Next+2>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x4                4                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000006    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `4`. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x4`. `rip` was `0x7ff6d9ff147c` and is now `0x7ff6d9ff147e`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 295, line 72: `call Factorial`

*calculate*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff147e <main.main_Next+2>:    call   0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1450     <Factorial.Factoria…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x4                4                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6d9ff1483    0x00007ffd15fe9e20
0x5ffe68:    0x0000000000000003    0x0000000000000006
0x5ffe78:    0x0000000000002042    0x00007ff6d9ff7040
0x5ffe88:    0x00007ff6d9ff10c9    0x00007ff600000002
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6d9ff1483`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6d9ff147e` and is now `0x7ff6d9ff1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `83 14 ff d9 f6 7f 00 00`. As a number that is `0x7ff6d9ff1483`.

#### Step 96 of 295, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1451     <Factorial.Factoria…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x4                4                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000004    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000006    0x0000000000002042
0x5ffe80:    0x00007ff6d9ff7040    0x00007ff6d9ff10c9
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `4` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff6d9ff1450` and is now `0x7ff6d9ff1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `04 00 00 00 00 00 00 00`. As a number that is `4`.

#### Step 97 of 295, line 43: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1451 <Factorial.Factorial_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1455     <Factorial.Factoria…
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x4                4                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000003    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 − 32 = 6290992 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe30`. `rip` was `0x7ff6d9ff1451` and is now `0x7ff6d9ff1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 98 of 295, line 44: `mov ebx, ecx`

*keep n*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1455 <Factorial.Factorial_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1457     <Factorial.Factoria…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x4                4                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000003    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `4`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6d9ff1455` and is now `0x7ff6d9ff1457`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 295, line 45: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1457 <Factorial.Factorial_Push_Registers+7>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145c     <Factorial.Factoria…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x4                4                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000003    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `7`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7` and is now `0x1`. `rip` was `0x7ff6d9ff1457` and is now `0x7ff6d9ff145c`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 295, line 46: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145c <Factorial.Factorial_Push_Registers+12>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145f     <Factorial.Factoria…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x4                4                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000003    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `1`. Secretly it subtracts: 4 − 1 = 3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d9ff145c` and is now `0x7ff6d9ff145f`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 295, line 47: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff145f <Factorial.Factorial_Push_Registers+15>:    jle    0x7ff6d9ff146c <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1461     <Factorial.Factoria…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x4                4                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000003    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6d9ff145f` and is now `0x7ff6d9ff1461`. The instruction is 2 bytes long (`7e 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 295, line 49: `lea ecx, [rbx-1]`

*load n - 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1461 <Factorial.Factorial_Smaller>:    lea    ecx,[rbx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1464     <Factorial.Factoria…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000003    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff6d9ff1483
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `4`. The result `3` goes into `ecx`.
- **Registers:**  `rcx` was `0x4` and is now `0x3`. `rip` was `0x7ff6d9ff1461` and is now `0x7ff6d9ff1464`. The instruction is 3 bytes long (`8d 4b ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 295, line 50: `call Factorial`

*solve the smaller task*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1464 <Factorial.Factorial_Smaller+3>:    call   0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1450     <Factorial.Factoria…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff6d9ff1469    0x00007ffd15fe98c0
0x5ffe38:    0x00000000005ffe68    0x0000000000000003
0x5ffe48:    0x0000000000000001    0x0000000000000004
0x5ffe58:    0x00007ff6d9ff1483    0x00007ffd15fe9e20
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6d9ff1469`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe28`. `rip` was `0x7ff6d9ff1464` and is now `0x7ff6d9ff1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe28`, holds `69 14 ff d9 f6 7f 00 00`. As a number that is `0x7ff6d9ff1469`.

#### Step 104 of 295, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1450 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1451     <Factorial.Factoria…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000004    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
0x5ffe40:    0x0000000000000003    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff6d9ff1483
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe28` becomes `0x5ffe20`. Then the number `4` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe20`. `rip` was `0x7ff6d9ff1450` and is now `0x7ff6d9ff1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe20`, holds `04 00 00 00 00 00 00 00`. As a number that is `4`.

#### Step 105 of 295, line 43: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1451 <Factorial.Factorial_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1455     <Factorial.Factoria…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000004    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 − 32 = 6290944 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe00`. `rip` was `0x7ff6d9ff1451` and is now `0x7ff6d9ff1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 106 of 295, line 44: `mov ebx, ecx`

*keep n*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1455 <Factorial.Factorial_Push_Registers+5>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff1457     <Factorial.Factoria…
* rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000004    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is `3`. Before, `ebx` held `4`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x4` and is now `0x3`. `rip` was `0x7ff6d9ff1455` and is now `0x7ff6d9ff1457`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 295, line 45: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x7ff6d9ff1457 <Factorial.Factorial_Push_Registers+7>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d9ff145c     <Factorial.Factoria…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x70df10           7397136                es     0x2b               43
  rbp 0x7ff6d9ff7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x70de80           7396992                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x00007ffd15fe98c0
0x5ffe10:    0x00007ff6d9ff7048    0x00007ffd15eb983e
0x5ffe20:    0x0000000000000004    0x00007ff6d9ff1469
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe68
(gdb) x/10xb 0x7ff6d9ff3000
0x7ff6d9ff3000 <__data_start__>:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x7ff6d9ff3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6d9ff1457` and is now `0x7ff6d9ff145c`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 107 of the 295 steps of `factorial`.** You find all of them in the extra book [30-recursion.pdf](../textbook/steps/30-recursion.pdf).

---

## More Programs

The extra book [30-recursion.pdf](../textbook/steps/30-recursion.pdf) shows the steps of the other programs of this chapter, too: `broken` (8), `flood` (717), `order` (43), `power` (36).

[Back to Week 42](WEEK042.md)
