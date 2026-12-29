# Week 2a: Every Line and Every Step in GDB

This is the second notebook of [Week 2](WEEK002.md), *Electricity and Switches: How a Transistor Becomes a One and a Zero*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `switch.asm`: the source code

```nasm
;
; FILE: switch.asm
;
; DESCRIPTION:
; A switch that is turned on and off six times.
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
  db        "The switch is %d", 10, 0                           ; line with a place for a number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Turns a switch on and off.
;
; @details One bit holds the state of the switch. 0 is off, 1 is on.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, 0                                              ; the switch is off
  mov       r12d, 6                                             ; six times
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the switch
  call      printf                                              ; show it
  xor       ebx, 1                                              ; turn 0 into 1, or 1 into 0
  dec       r12d                                                ; count down
  jnz       .main_Next                                          ; repeat until nothing is left
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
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
| 24       | `db "The switch is %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `main:`                        | The function `main` begins here. What it does: Turns a switch on and off. |
| 41       | `.main_Push_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 42       | `push rbx`                     | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 43       | `push r12`                     | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 44       | `sub rsp, 40`                  | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 45       | `mov ebx, 0`                   | It puts the number 0 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 46       | `mov r12d, 6`                  | It puts the number 6 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 47       | `.main_Next:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 48       | `lea rcx, [Text]`              | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 49       | `mov edx, ebx`                 | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 50       | `call printf`                  | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 51       | `xor ebx, 1`                   | It turns every bit of `ebx` around where the number 1 has a 1, and leaves the others alone. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 52       | `dec r12d`                     | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 53       | `jnz .main_Next`               | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 54       | `.main_Pop_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 55       | `xor eax, eax`                 | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 56       | `add rsp, 40`                  | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 57       | `pop r12`                      | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 58       | `pop rbx`                      | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 59       | `ret`                          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `switch` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK002
PS> nasm -f win64 switch.asm
PS> gcc switch.obj -o switch.exe
PS> gdb -q .\switch.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff644181450 in main ()
(gdb) x/i $rip
=> 0x7ff644181450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 2 switch
```

#### Step 1 of 46, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff644181450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff644187170     140695681134960        r8  0x7271e0           7500256              * rip    0x7ff644181451     <main+1>
  rbx 0x7ff644187040     140695681134656        r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6e4f6bf691ed     121287392793069        cs     0x33               51
  rdx 0x71def0           7462640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff644181490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff644187040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff644181450` and is now `0x7ff644181451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 18 44 f6 7f 00 00`. As a number that is `0x7ff644187040`.

#### Step 2 of 46, line 43: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff644181451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff644187170     140695681134960        r8  0x7271e0           7500256              * rip    0x7ff644181453     <main+3>
  rbx 0x7ff644187040     140695681134656        r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6e4f6bf691ed     121287392793069        cs     0x33               51
  rdx 0x71def0           7462640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff644187040
0x5ffe88:    0x00007ff6441810c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff644181490    0x00000000005ffedc
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff644181451` and is now `0x7ff644181453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 46, line 44: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff644181453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff644187170     140695681134960        r8  0x7271e0           7500256              * rip    0x7ff644181457     <main+7>
  rbx 0x7ff644187040     140695681134656        r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6e4f6bf691ed     121287392793069        cs     0x33               51
  rdx 0x71def0           7462640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff644181453` and is now `0x7ff644181457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 46, line 45: `mov ebx, 0`

*the switch is off*

```text
(gdb) x/i $rip
=> 0x7ff644181457 <main+7>:    mov    ebx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff644187170     140695681134960        r8  0x7271e0           7500256              * rip    0x7ff64418145c     <main+12>
* rbx 0x0                0                      r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6e4f6bf691ed     121287392793069        cs     0x33               51
  rdx 0x71def0           7462640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It puts the number `0` into `ebx`. That fills 4 bytes. Before, `ebx` held `0x44187040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff644187040` and is now `0x0`. `rip` was `0x7ff644181457` and is now `0x7ff64418145c`. The instruction is 5 bytes long (`bb 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 46, line 46: `mov r12d, 6`

*six times*

```text
(gdb) x/i $rip
=> 0x7ff64418145c <main+12>:    mov    r12d,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7ff644187170     140695681134960        r8  0x7271e0           7500256              * rip    0x7ff644181462     <main.main_Next>
  rbx 0x0                0                      r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6e4f6bf691ed     121287392793069        cs     0x33               51
  rdx 0x71def0           7462640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It puts the number `6` into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x6`. `rip` was `0x7ff64418145c` and is now `0x7ff644181462`. The instruction is 6 bytes long (`41 bc 06 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 46, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff644181462 <main.main_Next>:    lea    rcx,[rip+0x1b97]        # 0x7ff644183000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff644187170     140695681134960        r8  0x7271e0           7500256              * rip    0x7ff644181469     <main.main_Next+7>
  rbx 0x0                0                      r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
* rcx 0x7ff644183000     140695681118208        r10 0x6e4f6bf691ed     121287392793069        cs     0x33               51
  rdx 0x71def0           7462640                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff644183000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff644183000`. `rip` was `0x7ff644181462` and is now `0x7ff644181469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 46, line 49: `mov edx, ebx`

*load the switch*

```text
(gdb) x/i $rip
=> 0x7ff644181469 <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff644187170     140695681134960        r8  0x7271e0           7500256              * rip    0x7ff64418146b     <main.main_Next+9>
  rbx 0x0                0                      r9  0x7236f8           7485176                eflags 0x206              [ PF IF ]
  rcx 0x7ff644183000     140695681118208        r10 0x6e4f6bf691ed     121287392793069        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0`. Before, `edx` held `0x71def0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x71def0` and is now `0x0`. `rip` was `0x7ff644181469` and is now `0x7ff64418146b`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 46, line 50: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff64418146b <main.main_Next+9>:    call   0x7ff6441825e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x10               16                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181470     <main.main_Next+14>
  rbx 0x0                0                    * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x00000000007271e0    0x00000000007236f8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff644187170` and is now `0x10`. `rcx` was `0x7ff644183000` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x7271e0` and is now `0x7ffffffffffffffc`. `r9` was `0x7236f8` and is now `0x2042`. `r10` was `0x6e4f6bf691ed` and is now `0x5ffa6f`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff64418146b` and is now `0x7ff644181470`. The instruction is 5 bytes long (`e8 70 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 46, line 51: `xor ebx, 1`

*turn 0 into 1, or 1 into 0*

```text
(gdb) x/i $rip
=> 0x7ff644181470 <main.main_Next+14>:    xor    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181473     <main.main_Next+17>
* rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x00000000007271e0    0x00000000007236f8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff644181470` and is now `0x7ff644181473`. The instruction is 3 bytes long (`83 f3 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 46, line 52: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff644181473 <main.main_Next+17>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181476     <main.main_Next+20>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x00000000007271e0    0x00000000007236f8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `r12d` held `6`. `dec` subtracts 1, and now it holds `5`.
- **Registers:**  `r12` was `0x6` and is now `0x5`. `rip` was `0x7ff644181473` and is now `0x7ff644181476`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 46, line 53: `jnz .main_Next`

*repeat until nothing is left*

```text
(gdb) x/i $rip
=> 0x7ff644181476 <main.main_Next+20>:    jne    0x7ff644181462 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181462     <main.main_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x00000000007271e0    0x00000000007236f8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff644181476` and is now `0x7ff644181462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 46, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff644181462 <main.main_Next>:    lea    rcx,[rip+0x1b97]        # 0x7ff644183000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181469     <main.main_Next+7>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff644183000     140695681118208        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x00000000007271e0    0x00000000007236f8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff644183000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff644183000`. `rip` was `0x7ff644181462` and is now `0x7ff644181469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 46, line 49: `mov edx, ebx`

*load the switch*

```text
(gdb) x/i $rip
=> 0x7ff644181469 <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64418146b     <main.main_Next+9>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff644183000     140695681118208        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x00000000007271e0    0x00000000007236f8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff644181469` and is now `0x7ff64418146b`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 46, line 50: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff64418146b <main.main_Next+9>:    call   0x7ff6441825e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181470     <main.main_Next+14>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff644183000` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `rip` was `0x7ff64418146b` and is now `0x7ff644181470`. The instruction is 5 bytes long (`e8 70 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 46, line 51: `xor ebx, 1`

*turn 0 into 1, or 1 into 0*

```text
(gdb) x/i $rip
=> 0x7ff644181470 <main.main_Next+14>:    xor    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181473     <main.main_Next+17>
* rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rbx` was `0x1` and is now `0x0`. `rip` was `0x7ff644181470` and is now `0x7ff644181473`. The instruction is 3 bytes long (`83 f3 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 46, line 52: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff644181473 <main.main_Next+17>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181476     <main.main_Next+20>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `r12d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r12` was `0x5` and is now `0x4`. `rip` was `0x7ff644181473` and is now `0x7ff644181476`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 46, line 53: `jnz .main_Next`

*repeat until nothing is left*

```text
(gdb) x/i $rip
=> 0x7ff644181476 <main.main_Next+20>:    jne    0x7ff644181462 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181462     <main.main_Next>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff644181476` and is now `0x7ff644181462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 46, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff644181462 <main.main_Next>:    lea    rcx,[rip+0x1b97]        # 0x7ff644183000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181469     <main.main_Next+7>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff644183000     140695681118208        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff644183000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff644183000`. `rip` was `0x7ff644181462` and is now `0x7ff644181469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 46, line 49: `mov edx, ebx`

*load the switch*

```text
(gdb) x/i $rip
=> 0x7ff644181469 <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64418146b     <main.main_Next+9>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff644183000     140695681118208        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff644181469` and is now `0x7ff64418146b`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 46, line 50: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff64418146b <main.main_Next+9>:    call   0x7ff6441825e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181470     <main.main_Next+14>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff644183000` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff64418146b` and is now `0x7ff644181470`. The instruction is 5 bytes long (`e8 70 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 46, line 51: `xor ebx, 1`

*turn 0 into 1, or 1 into 0*

```text
(gdb) x/i $rip
=> 0x7ff644181470 <main.main_Next+14>:    xor    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181473     <main.main_Next+17>
* rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff644181470` and is now `0x7ff644181473`. The instruction is 3 bytes long (`83 f3 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 46, line 52: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff644181473 <main.main_Next+17>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181476     <main.main_Next+20>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x7ff644181473` and is now `0x7ff644181476`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 46, line 53: `jnz .main_Next`

*repeat until nothing is left*

```text
(gdb) x/i $rip
=> 0x7ff644181476 <main.main_Next+20>:    jne    0x7ff644181462 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181462     <main.main_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff644181476` and is now `0x7ff644181462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 46, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff644181462 <main.main_Next>:    lea    rcx,[rip+0x1b97]        # 0x7ff644183000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181469     <main.main_Next+7>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff644183000     140695681118208        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff644183000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff644183000`. `rip` was `0x7ff644181462` and is now `0x7ff644181469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 46, line 49: `mov edx, ebx`

*load the switch*

```text
(gdb) x/i $rip
=> 0x7ff644181469 <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64418146b     <main.main_Next+9>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff644183000     140695681118208        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff644181469` and is now `0x7ff64418146b`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 46, line 50: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff64418146b <main.main_Next+9>:    call   0x7ff6441825e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181470     <main.main_Next+14>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff644183000` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `rip` was `0x7ff64418146b` and is now `0x7ff644181470`. The instruction is 5 bytes long (`e8 70 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 46, line 51: `xor ebx, 1`

*turn 0 into 1, or 1 into 0*

```text
(gdb) x/i $rip
=> 0x7ff644181470 <main.main_Next+14>:    xor    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181473     <main.main_Next+17>
* rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rbx` was `0x1` and is now `0x0`. `rip` was `0x7ff644181470` and is now `0x7ff644181473`. The instruction is 3 bytes long (`83 f3 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 46, line 52: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff644181473 <main.main_Next+17>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181476     <main.main_Next+20>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x7ff644181473` and is now `0x7ff644181476`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 46, line 53: `jnz .main_Next`

*repeat until nothing is left*

```text
(gdb) x/i $rip
=> 0x7ff644181476 <main.main_Next+20>:    jne    0x7ff644181462 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181462     <main.main_Next>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff644181476` and is now `0x7ff644181462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 46, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff644181462 <main.main_Next>:    lea    rcx,[rip+0x1b97]        # 0x7ff644183000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181469     <main.main_Next+7>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff644183000     140695681118208        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff644183000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff644183000`. `rip` was `0x7ff644181462` and is now `0x7ff644181469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 46, line 49: `mov edx, ebx`

*load the switch*

```text
(gdb) x/i $rip
=> 0x7ff644181469 <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64418146b     <main.main_Next+9>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff644183000     140695681118208        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff644181469` and is now `0x7ff64418146b`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 46, line 50: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff64418146b <main.main_Next+9>:    call   0x7ff6441825e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181470     <main.main_Next+14>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff644183000` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff64418146b` and is now `0x7ff644181470`. The instruction is 5 bytes long (`e8 70 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 46, line 51: `xor ebx, 1`

*turn 0 into 1, or 1 into 0*

```text
(gdb) x/i $rip
=> 0x7ff644181470 <main.main_Next+14>:    xor    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181473     <main.main_Next+17>
* rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff644181470` and is now `0x7ff644181473`. The instruction is 3 bytes long (`83 f3 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 46, line 52: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff644181473 <main.main_Next+17>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181476     <main.main_Next+20>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x7ff644181473` and is now `0x7ff644181476`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 46, line 53: `jnz .main_Next`

*repeat until nothing is left*

```text
(gdb) x/i $rip
=> 0x7ff644181476 <main.main_Next+20>:    jne    0x7ff644181462 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181462     <main.main_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff644181476` and is now `0x7ff644181462`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 46, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff644181462 <main.main_Next>:    lea    rcx,[rip+0x1b97]        # 0x7ff644183000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181469     <main.main_Next+7>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff644183000     140695681118208        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff644183000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff644183000`. `rip` was `0x7ff644181462` and is now `0x7ff644181469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 46, line 49: `mov edx, ebx`

*load the switch*

```text
(gdb) x/i $rip
=> 0x7ff644181469 <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64418146b     <main.main_Next+9>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff644183000     140695681118208        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff644181469` and is now `0x7ff64418146b`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 46, line 50: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff64418146b <main.main_Next+9>:    call   0x7ff6441825e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181470     <main.main_Next+14>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff644183000` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `rip` was `0x7ff64418146b` and is now `0x7ff644181470`. The instruction is 5 bytes long (`e8 70 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 46, line 51: `xor ebx, 1`

*turn 0 into 1, or 1 into 0*

```text
(gdb) x/i $rip
=> 0x7ff644181470 <main.main_Next+14>:    xor    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181473     <main.main_Next+17>
* rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rbx` was `0x1` and is now `0x0`. `rip` was `0x7ff644181470` and is now `0x7ff644181473`. The instruction is 3 bytes long (`83 f3 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 46, line 52: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff644181473 <main.main_Next+17>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181476     <main.main_Next+20>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff644181473` and is now `0x7ff644181476`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 46, line 53: `jnz .main_Next`

*repeat until nothing is left*

```text
(gdb) x/i $rip
=> 0x7ff644181476 <main.main_Next+20>:    jne    0x7ff644181462 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181478     <main.main_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff644181476` and is now `0x7ff644181478`. The instruction is 2 bytes long (`75 ea`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 46, line 55: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff644181478 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64418147a     <main.main_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff644187040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 16 (in hex `0x10`).
- **Registers:**  `rax` was `0x10` and is now `0x0`. `rip` was `0x7ff644181478` and is now `0x7ff64418147a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 46, line 56: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff64418147a <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64418147e     <main.main_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff644187040
0x5ffe88:    0x00007ff6441810c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff644181490    0x00000000005ffedc
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff64418147a` and is now `0x7ff64418147e`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 44 of 46, line 57: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff64418147e <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181480     <main.main_Pop_Regi…
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff644187040    0x00007ff6441810c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff644181490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff64418147e` and is now `0x7ff644181480`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 46, line 58: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff644181480 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff644181481     <main.main_Pop_Regi…
* rbx 0x7ff644187040     140695681134656        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6441810c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff644181490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff644187040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x0` and is now `0x7ff644187040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff644181480` and is now `0x7ff644181481`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 18 44 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 46, line 59: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff644181481 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6441810c9     <__tmainCRTStartup+…
  rbx 0x7ff644187040     140695681134656        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71def0           7462640                es     0x2b               43
  rbp 0x7ff644187048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x71de70           7462512                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff644181490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/18xb 0x7ff644183000
0x7ff644183000 <__data_start__>:    0x54    0x68    0x65    0x20    0x73    0x77    0x69    0x74
0x7ff644183008 <__data_start__+8>:    0x63    0x68    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff644183010 <__data_start__+16>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6441810c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff644181481` and is now `0x7ff6441810c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 18 44 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

[Back to Week 2](WEEK002.md)
