# Week 3a: Every Line and Every Step in GDB

This is the second notebook of [Week 3](WEEK003.md), *Binary: Counting with Two Digits and Naming the Bits of a Byte*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `binary.asm`: the source code

```nasm
;
; FILE: binary.asm
;
; DESCRIPTION:
; Shows a number the way it stands in the machine.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NUMBER                        equ 42                            ; number to show
BITS_OF_BYTE                  equ 8                             ; bits in one byte

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Start:
  db        "%d is ", 0                                         ; words before the bits
Text_Bit:
  db        "%d", 0                                             ; one bit
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the eight bits of a number.
;
; @details It always looks at the highest bit, and then moves all bits one place to the left.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, NUMBER                                         ; load the number
  mov       r12d, BITS_OF_BYTE                                  ; load the number of bits
  lea       rcx, [Text_Start]                                   ; load address of the words
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show both
.main_Next:
  mov       edx, ebx                                            ; copy the number
  shr       edx, 7                                              ; move the highest bit down
  and       edx, 1                                              ; keep only this bit
  lea       rcx, [Text_Bit]                                     ; load address of the text
  call      printf                                              ; show the bit
  shl       ebx, 1                                              ; move all bits to the left
  dec       r12d                                                ; count down
  jnz       .main_Next                                          ; repeat for all bits
  lea       rcx, [Text_End]                                     ; load address of the new line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                 | **What it does**                                             |
| -------- | ------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`            | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`          | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`            | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `NUMBER equ 42`          | It gives a number a name: `NUMBER` means `42` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `BITS_OF_BYTE equ 8`     | It gives a number a name: `BITS_OF_BYTE` means `8` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`          | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Text_Start:`            | A name for the memory that follows. In the code, `Text_Start` is the address of its first byte, and `[Text_Start]` is what lies there. |
| 27       | `db "%d is ", 0`         | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 28       | `Text_Bit:`              | A name for the memory that follows. In the code, `Text_Bit` is the address of its first byte, and `[Text_Bit]` is what lies there. |
| 29       | `db "%d", 0`             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 30       | `Text_End:`              | A name for the memory that follows. In the code, `Text_End` is the address of its first byte, and `[Text_End]` is what lies there. |
| 31       | `db 10, 0`               | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 37       | `section .text`          | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `main:`                  | The function `main` begins here. What it does: Shows the eight bits of a number. |
| 48       | `.main_Push_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 49       | `push rbx`               | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 50       | `push r12`               | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `sub rsp, 40`            | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 52       | `mov ebx, NUMBER`        | It puts the number `NUMBER` (that is 42) into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 53       | `mov r12d, BITS_OF_BYTE` | It puts the number `BITS_OF_BYTE` (that is 8) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 54       | `lea rcx, [Text_Start]`  | It works out the address of `Text_Start` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `mov edx, ebx`           | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 56       | `call printf`            | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 57       | `.main_Next:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 58       | `mov edx, ebx`           | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 59       | `shr edx, 7`             | It moves all bits of `edx` 7 places to the right. Zeros come in at the left. That is the same as dividing by 128, and the rest is lost. Writing to `edx` sets the upper half of `rdx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 60       | `and edx, 1`             | It keeps the bits of `edx` where the number 1 also has a 1, and sets all others to 0. Writing to `edx` sets the upper half of `rdx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 61       | `lea rcx, [Text_Bit]`    | It works out the address of `Text_Bit` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `call printf`            | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 63       | `shl ebx, 1`             | It moves all bits of `ebx` 1 place to the left. Zeros come in at the right. That is the same as multiplying by 2. Writing to `ebx` sets the upper half of `rbx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 64       | `dec r12d`               | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 65       | `jnz .main_Next`         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 66       | `lea rcx, [Text_End]`    | It works out the address of `Text_End` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `call printf`            | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 68       | `.main_Pop_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 69       | `xor eax, eax`           | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `add rsp, 40`            | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 71       | `pop r12`                | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 72       | `pop rbx`                | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 73       | `ret`                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `binary` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK003
PS> nasm -f win64 binary.asm
PS> gcc binary.obj -o binary.exe
PS> gdb -q .\binary.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff73c731450 in main ()
(gdb) x/i $rip
=> 0x7ff73c731450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 3 binary
```

#### Step 1 of 79, line 49: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff73c731450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff73c737170     140699847848304        r8  0x1171e0           1143264              * rip    0x7ff73c731451     <main+1>
  rbx 0x7ff73c737040     140699847848000        r9  0x1136f8           1128184                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7de9f19f90fc     138443734618364        cs     0x33               51
  rdx 0x10def0           1105648                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73c7314b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff73c737040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff73c731450` and is now `0x7ff73c731451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 73 3c f7 7f 00 00`. As a number that is `0x7ff73c737040`.

#### Step 2 of 79, line 50: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff73c731451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff73c737170     140699847848304        r8  0x1171e0           1143264              * rip    0x7ff73c731453     <main+3>
  rbx 0x7ff73c737040     140699847848000        r9  0x1136f8           1128184                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7de9f19f90fc     138443734618364        cs     0x33               51
  rdx 0x10def0           1105648                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff73c737040
0x5ffe88:    0x00007ff73c7310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73c7314b0    0x00000000005ffedc
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff73c731451` and is now `0x7ff73c731453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 79, line 51: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff73c731453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff73c737170     140699847848304        r8  0x1171e0           1143264              * rip    0x7ff73c731457     <main+7>
  rbx 0x7ff73c737040     140699847848000        r9  0x1136f8           1128184                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7de9f19f90fc     138443734618364        cs     0x33               51
  rdx 0x10def0           1105648                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff73c731453` and is now `0x7ff73c731457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 79, line 52: `mov ebx, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff73c731457 <main+7>:    mov    ebx,0x2a
(gdb) stepi
(gdb) info registers
  rax 0x7ff73c737170     140699847848304        r8  0x1171e0           1143264              * rip    0x7ff73c73145c     <main+12>
* rbx 0x2a               42                     r9  0x1136f8           1128184                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7de9f19f90fc     138443734618364        cs     0x33               51
  rdx 0x10def0           1105648                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It puts the number 42 (in hex `0x2a`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0x3c737040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff73c737040` and is now `0x2a`. `rip` was `0x7ff73c731457` and is now `0x7ff73c73145c`. The instruction is 5 bytes long (`bb 2a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 79, line 53: `mov r12d, BITS_OF_BYTE`

*load the number of bits*

```text
(gdb) x/i $rip
=> 0x7ff73c73145c <main+12>:    mov    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ff73c737170     140699847848304        r8  0x1171e0           1143264              * rip    0x7ff73c731462     <main+18>
  rbx 0x2a               42                     r9  0x1136f8           1128184                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7de9f19f90fc     138443734618364        cs     0x33               51
  rdx 0x10def0           1105648                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It puts the number `8` into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x8`. `rip` was `0x7ff73c73145c` and is now `0x7ff73c731462`. The instruction is 6 bytes long (`41 bc 08 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 79, line 54: `lea rcx, [Text_Start]`

*load address of the words*

```text
(gdb) x/i $rip
=> 0x7ff73c731462 <main+18>:    lea    rcx,[rip+0x1b97]        # 0x7ff73c733000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff73c737170     140699847848304        r8  0x1171e0           1143264              * rip    0x7ff73c731469     <main+25>
  rbx 0x2a               42                     r9  0x1136f8           1128184                eflags 0x206              [ PF IF ]
* rcx 0x7ff73c733000     140699847831552        r10 0x7de9f19f90fc     138443734618364        cs     0x33               51
  rdx 0x10def0           1105648                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73c733000` goes into `rcx`. This is the address of `Text_Start`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff73c733000`. `rip` was `0x7ff73c731462` and is now `0x7ff73c731469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 79, line 55: `mov edx, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff73c731469 <main+25>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff73c737170     140699847848304        r8  0x1171e0           1143264              * rip    0x7ff73c73146b     <main+27>
  rbx 0x2a               42                     r9  0x1136f8           1128184                eflags 0x206              [ PF IF ]
  rcx 0x7ff73c733000     140699847831552        r10 0x7de9f19f90fc     138443734618364        cs     0x33               51
* rdx 0x2a               42                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 42 (in hex `0x2a`). Before, `edx` held `0x10def0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10def0` and is now `0x2a`. `rip` was `0x7ff73c731469` and is now `0x7ff73c73146b`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 79, line 56: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff73c73146b <main+27>:    call   0x7ff73c732600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x6                6                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731470     <main.main_Next>
  rbx 0x2a               42                   * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x000000000000002a
0x5ffe60:    0x00000000001171e0    0x00000000001136f8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff73c737170` and is now `0x6`. `rcx` was `0x7ff73c733000` and is now `0x5ffda0`. `rdx` was `0x2a` and is now `0x10000`. `r8` was `0x1171e0` and is now `0x7ffffffffffffffc`. `r9` was `0x1136f8` and is now `0x2042`. `r10` was `0x7de9f19f90fc` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff73c73146b` and is now `0x7ff73c731470`. The instruction is 5 bytes long (`e8 90 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 79, line 58: `mov edx, ebx`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff73c731470 <main.main_Next>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731472     <main.main_Next+2>
  rbx 0x2a               42                     r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
* rdx 0x2a               42                     r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x000000000000002a
0x5ffe60:    0x00000000001171e0    0x00000000001136f8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 42 (in hex `0x2a`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2a`. `rip` was `0x7ff73c731470` and is now `0x7ff73c731472`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 79, line 59: `shr edx, 7`

*move the highest bit down*

```text
(gdb) x/i $rip
=> 0x7ff73c731472 <main.main_Next+2>:    shr    edx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731475     <main.main_Next+5>
  rbx 0x2a               42                     r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x000000000000002a
0x5ffe60:    0x00000000001171e0    0x00000000001136f8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `edx` 7 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0010 1010 before = 420000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rdx` was `0x2a` and is now `0x0`. `rip` was `0x7ff73c731472` and is now `0x7ff73c731475`. The instruction is 3 bytes long (`c1 ea 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 79, line 60: `and edx, 1`

*keep only this bit*

```text
(gdb) x/i $rip
=> 0x7ff73c731475 <main.main_Next+5>:    and    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731478     <main.main_Next+8>
  rbx 0x2a               42                     r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x000000000000002a
0x5ffe60:    0x00000000001171e0    0x00000000001136f8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff73c731475` and is now `0x7ff73c731478`. The instruction is 3 bytes long (`83 e2 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 79, line 61: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff73c731478 <main.main_Next+8>:    lea    rcx,[rip+0x1b88]        # 0x7ff73c733007 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c73147f     <main.main_Next+15>
  rbx 0x2a               42                     r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff73c733007     140699847831559        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x000000000000002a
0x5ffe60:    0x00000000001171e0    0x00000000001136f8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73c733007` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff73c733007`. `rip` was `0x7ff73c731478` and is now `0x7ff73c73147f`. The instruction is 7 bytes long (`48 8d 0d 88 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 79, line 62: `call printf`

*show the bit*

```text
(gdb) x/i $rip
=> 0x7ff73c73147f <main.main_Next+15>:    call   0x7ff73c732600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731484     <main.main_Next+20>
  rbx 0x2a               42                   * r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x6` and is now `0x1`. `rcx` was `0x7ff73c733007` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r9` was `0x2042` and is now `0x5ff840`. `r10` was `0x1` and is now `0x5ffa6f`. `rip` was `0x7ff73c73147f` and is now `0x7ff73c731484`. The instruction is 5 bytes long (`e8 7c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 79, line 63: `shl ebx, 1`

*move all bits to the left*

```text
(gdb) x/i $rip
=> 0x7ff73c731484 <main.main_Next+20>:    shl    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731486     <main.main_Next+22>
* rbx 0x54               84                     r9  0x5ff840           6289472              * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x8                8                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0010 1010 before = 420000 0000 0000 0000 0000 0000 0101 0100 after = 84`
- **Registers:**  `rbx` was `0x2a` and is now `0x54`. `rip` was `0x7ff73c731484` and is now `0x7ff73c731486`. The instruction is 2 bytes long (`d1 e3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 79, line 64: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff73c731486 <main.main_Next+22>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731489     <main.main_Next+25>
  rbx 0x54               84                     r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `r12d` held `8`. `dec` subtracts 1, and now it holds `7`.
- **Registers:**  `r12` was `0x8` and is now `0x7`. `rip` was `0x7ff73c731486` and is now `0x7ff73c731489`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 79, line 65: `jnz .main_Next`

*repeat for all bits*

```text
(gdb) x/i $rip
=> 0x7ff73c731489 <main.main_Next+25>:    jne    0x7ff73c731470 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731470     <main.main_Next>
  rbx 0x54               84                     r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff73c731489` and is now `0x7ff73c731470`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 79, line 58: `mov edx, ebx`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff73c731470 <main.main_Next>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731472     <main.main_Next+2>
  rbx 0x54               84                     r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x54               84                     r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 84 (in hex `0x54`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x54`. `rip` was `0x7ff73c731470` and is now `0x7ff73c731472`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 79, line 59: `shr edx, 7`

*move the highest bit down*

```text
(gdb) x/i $rip
=> 0x7ff73c731472 <main.main_Next+2>:    shr    edx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731475     <main.main_Next+5>
  rbx 0x54               84                     r9  0x5ff840           6289472              * eflags 0x247              [ CF PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `edx` 7 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0101 0100 before = 840000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rdx` was `0x54` and is now `0x0`. `rip` was `0x7ff73c731472` and is now `0x7ff73c731475`. The instruction is 3 bytes long (`c1 ea 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 79, line 60: `and edx, 1`

*keep only this bit*

```text
(gdb) x/i $rip
=> 0x7ff73c731475 <main.main_Next+5>:    and    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731478     <main.main_Next+8>
  rbx 0x54               84                     r9  0x5ff840           6289472              * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff73c731475` and is now `0x7ff73c731478`. The instruction is 3 bytes long (`83 e2 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 79, line 61: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff73c731478 <main.main_Next+8>:    lea    rcx,[rip+0x1b88]        # 0x7ff73c733007 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c73147f     <main.main_Next+15>
  rbx 0x54               84                     r9  0x5ff840           6289472                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff73c733007     140699847831559        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73c733007` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff73c733007`. `rip` was `0x7ff73c731478` and is now `0x7ff73c73147f`. The instruction is 7 bytes long (`48 8d 0d 88 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 79, line 62: `call printf`

*show the bit*

```text
(gdb) x/i $rip
=> 0x7ff73c73147f <main.main_Next+15>:    call   0x7ff73c732600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731484     <main.main_Next+20>
  rbx 0x54               84                     r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff73c733007` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff73c73147f` and is now `0x7ff73c731484`. The instruction is 5 bytes long (`e8 7c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 79, line 63: `shl ebx, 1`

*move all bits to the left*

```text
(gdb) x/i $rip
=> 0x7ff73c731484 <main.main_Next+20>:    shl    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731486     <main.main_Next+22>
* rbx 0xa8               168                    r9  0x5ff840           6289472              * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7                7                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0101 0100 before = 840000 0000 0000 0000 0000 0000 1010 1000 after = 168`
- **Registers:**  `rbx` was `0x54` and is now `0xa8`. `rip` was `0x7ff73c731484` and is now `0x7ff73c731486`. The instruction is 2 bytes long (`d1 e3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 79, line 64: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff73c731486 <main.main_Next+22>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731489     <main.main_Next+25>
  rbx 0xa8               168                    r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `r12d` held `7`. `dec` subtracts 1, and now it holds `6`.
- **Registers:**  `r12` was `0x7` and is now `0x6`. `rip` was `0x7ff73c731486` and is now `0x7ff73c731489`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 79, line 65: `jnz .main_Next`

*repeat for all bits*

```text
(gdb) x/i $rip
=> 0x7ff73c731489 <main.main_Next+25>:    jne    0x7ff73c731470 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731470     <main.main_Next>
  rbx 0xa8               168                    r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff73c731489` and is now `0x7ff73c731470`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 79, line 58: `mov edx, ebx`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff73c731470 <main.main_Next>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731472     <main.main_Next+2>
  rbx 0xa8               168                    r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0xa8               168                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 168 (in hex `0xa8`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xa8`. `rip` was `0x7ff73c731470` and is now `0x7ff73c731472`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 79, line 59: `shr edx, 7`

*move the highest bit down*

```text
(gdb) x/i $rip
=> 0x7ff73c731472 <main.main_Next+2>:    shr    edx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731475     <main.main_Next+5>
  rbx 0xa8               168                    r9  0x5ff840           6289472              * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `edx` 7 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 1010 1000 before = 1680000 0000 0000 0000 0000 0000 0000 0001 after = 1`
- **Registers:**  `rdx` was `0xa8` and is now `0x1`. `rip` was `0x7ff73c731472` and is now `0x7ff73c731475`. The instruction is 3 bytes long (`c1 ea 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 79, line 60: `and edx, 1`

*keep only this bit*

```text
(gdb) x/i $rip
=> 0x7ff73c731475 <main.main_Next+5>:    and    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731478     <main.main_Next+8>
  rbx 0xa8               168                    r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff73c731475` and is now `0x7ff73c731478`. The instruction is 3 bytes long (`83 e2 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 79, line 61: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff73c731478 <main.main_Next+8>:    lea    rcx,[rip+0x1b88]        # 0x7ff73c733007 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c73147f     <main.main_Next+15>
  rbx 0xa8               168                    r9  0x5ff840           6289472                eflags 0x202              [ IF ]
* rcx 0x7ff73c733007     140699847831559        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73c733007` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff73c733007`. `rip` was `0x7ff73c731478` and is now `0x7ff73c73147f`. The instruction is 7 bytes long (`48 8d 0d 88 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 79, line 62: `call printf`

*show the bit*

```text
(gdb) x/i $rip
=> 0x7ff73c73147f <main.main_Next+15>:    call   0x7ff73c732600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731484     <main.main_Next+20>
  rbx 0xa8               168                    r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff73c733007` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `rip` was `0x7ff73c73147f` and is now `0x7ff73c731484`. The instruction is 5 bytes long (`e8 7c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 79, line 63: `shl ebx, 1`

*move all bits to the left*

```text
(gdb) x/i $rip
=> 0x7ff73c731484 <main.main_Next+20>:    shl    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731486     <main.main_Next+22>
* rbx 0x150              336                    r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 1010 1000 before = 1680000 0000 0000 0000 0000 0001 0101 0000 after = 336`
- **Registers:**  `rbx` was `0xa8` and is now `0x150`. `rip` was `0x7ff73c731484` and is now `0x7ff73c731486`. The instruction is 2 bytes long (`d1 e3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 79, line 64: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff73c731486 <main.main_Next+22>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731489     <main.main_Next+25>
  rbx 0x150              336                    r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `r12d` held `6`. `dec` subtracts 1, and now it holds `5`.
- **Registers:**  `r12` was `0x6` and is now `0x5`. `rip` was `0x7ff73c731486` and is now `0x7ff73c731489`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 79, line 65: `jnz .main_Next`

*repeat for all bits*

```text
(gdb) x/i $rip
=> 0x7ff73c731489 <main.main_Next+25>:    jne    0x7ff73c731470 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731470     <main.main_Next>
  rbx 0x150              336                    r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff73c731489` and is now `0x7ff73c731470`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 79, line 58: `mov edx, ebx`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff73c731470 <main.main_Next>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731472     <main.main_Next+2>
  rbx 0x150              336                    r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x150              336                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 336 (in hex `0x150`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x150`. `rip` was `0x7ff73c731470` and is now `0x7ff73c731472`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 79, line 59: `shr edx, 7`

*move the highest bit down*

```text
(gdb) x/i $rip
=> 0x7ff73c731472 <main.main_Next+2>:    shr    edx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731475     <main.main_Next+5>
  rbx 0x150              336                    r9  0x5ff840           6289472              * eflags 0x203              [ CF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `edx` 7 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0001 0101 0000 before = 3360000 0000 0000 0000 0000 0000 0000 0010 after = 2`
- **Registers:**  `rdx` was `0x150` and is now `0x2`. `rip` was `0x7ff73c731472` and is now `0x7ff73c731475`. The instruction is 3 bytes long (`c1 ea 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 79, line 60: `and edx, 1`

*keep only this bit*

```text
(gdb) x/i $rip
=> 0x7ff73c731475 <main.main_Next+5>:    and    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731478     <main.main_Next+8>
  rbx 0x150              336                    r9  0x5ff840           6289472              * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0010 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rdx` was `0x2` and is now `0x0`. `rip` was `0x7ff73c731475` and is now `0x7ff73c731478`. The instruction is 3 bytes long (`83 e2 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 79, line 61: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff73c731478 <main.main_Next+8>:    lea    rcx,[rip+0x1b88]        # 0x7ff73c733007 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c73147f     <main.main_Next+15>
  rbx 0x150              336                    r9  0x5ff840           6289472                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff73c733007     140699847831559        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73c733007` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff73c733007`. `rip` was `0x7ff73c731478` and is now `0x7ff73c73147f`. The instruction is 7 bytes long (`48 8d 0d 88 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 79, line 62: `call printf`

*show the bit*

```text
(gdb) x/i $rip
=> 0x7ff73c73147f <main.main_Next+15>:    call   0x7ff73c732600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731484     <main.main_Next+20>
  rbx 0x150              336                    r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff73c733007` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff73c73147f` and is now `0x7ff73c731484`. The instruction is 5 bytes long (`e8 7c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 79, line 63: `shl ebx, 1`

*move all bits to the left*

```text
(gdb) x/i $rip
=> 0x7ff73c731484 <main.main_Next+20>:    shl    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731486     <main.main_Next+22>
* rbx 0x2a0              672                    r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0001 0101 0000 before = 3360000 0000 0000 0000 0000 0010 1010 0000 after = 672`
- **Registers:**  `rbx` was `0x150` and is now `0x2a0`. `rip` was `0x7ff73c731484` and is now `0x7ff73c731486`. The instruction is 2 bytes long (`d1 e3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 79, line 64: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff73c731486 <main.main_Next+22>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731489     <main.main_Next+25>
  rbx 0x2a0              672                    r9  0x5ff840           6289472              * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `r12d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r12` was `0x5` and is now `0x4`. `rip` was `0x7ff73c731486` and is now `0x7ff73c731489`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 79, line 65: `jnz .main_Next`

*repeat for all bits*

```text
(gdb) x/i $rip
=> 0x7ff73c731489 <main.main_Next+25>:    jne    0x7ff73c731470 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731470     <main.main_Next>
  rbx 0x2a0              672                    r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff73c731489` and is now `0x7ff73c731470`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 79, line 58: `mov edx, ebx`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff73c731470 <main.main_Next>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731472     <main.main_Next+2>
  rbx 0x2a0              672                    r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x2a0              672                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 672 (in hex `0x2a0`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2a0`. `rip` was `0x7ff73c731470` and is now `0x7ff73c731472`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 79, line 59: `shr edx, 7`

*move the highest bit down*

```text
(gdb) x/i $rip
=> 0x7ff73c731472 <main.main_Next+2>:    shr    edx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731475     <main.main_Next+5>
  rbx 0x2a0              672                    r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x5                5                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `edx` 7 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0010 1010 0000 before = 6720000 0000 0000 0000 0000 0000 0000 0101 after = 5`
- **Registers:**  `rdx` was `0x2a0` and is now `0x5`. `rip` was `0x7ff73c731472` and is now `0x7ff73c731475`. The instruction is 3 bytes long (`c1 ea 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 79, line 60: `and edx, 1`

*keep only this bit*

```text
(gdb) x/i $rip
=> 0x7ff73c731475 <main.main_Next+5>:    and    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731478     <main.main_Next+8>
  rbx 0x2a0              672                    r9  0x5ff840           6289472              * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0101 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rdx` was `0x5` and is now `0x1`. `rip` was `0x7ff73c731475` and is now `0x7ff73c731478`. The instruction is 3 bytes long (`83 e2 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 79, line 61: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff73c731478 <main.main_Next+8>:    lea    rcx,[rip+0x1b88]        # 0x7ff73c733007 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c73147f     <main.main_Next+15>
  rbx 0x2a0              672                    r9  0x5ff840           6289472                eflags 0x202              [ IF ]
* rcx 0x7ff73c733007     140699847831559        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73c733007` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff73c733007`. `rip` was `0x7ff73c731478` and is now `0x7ff73c73147f`. The instruction is 7 bytes long (`48 8d 0d 88 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 79, line 62: `call printf`

*show the bit*

```text
(gdb) x/i $rip
=> 0x7ff73c73147f <main.main_Next+15>:    call   0x7ff73c732600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731484     <main.main_Next+20>
  rbx 0x2a0              672                    r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff73c733007` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `rip` was `0x7ff73c73147f` and is now `0x7ff73c731484`. The instruction is 5 bytes long (`e8 7c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 79, line 63: `shl ebx, 1`

*move all bits to the left*

```text
(gdb) x/i $rip
=> 0x7ff73c731484 <main.main_Next+20>:    shl    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731486     <main.main_Next+22>
* rbx 0x540              1344                   r9  0x5ff840           6289472              * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0010 1010 0000 before = 6720000 0000 0000 0000 0000 0101 0100 0000 after = 1344`
- **Registers:**  `rbx` was `0x2a0` and is now `0x540`. `rip` was `0x7ff73c731484` and is now `0x7ff73c731486`. The instruction is 2 bytes long (`d1 e3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 79, line 64: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff73c731486 <main.main_Next+22>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731489     <main.main_Next+25>
  rbx 0x540              1344                   r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x7ff73c731486` and is now `0x7ff73c731489`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 79, line 65: `jnz .main_Next`

*repeat for all bits*

```text
(gdb) x/i $rip
=> 0x7ff73c731489 <main.main_Next+25>:    jne    0x7ff73c731470 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731470     <main.main_Next>
  rbx 0x540              1344                   r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff73c731489` and is now `0x7ff73c731470`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 79, line 58: `mov edx, ebx`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff73c731470 <main.main_Next>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731472     <main.main_Next+2>
  rbx 0x540              1344                   r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x540              1344                   r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 1344 (in hex `0x540`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x540`. `rip` was `0x7ff73c731470` and is now `0x7ff73c731472`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 79, line 59: `shr edx, 7`

*move the highest bit down*

```text
(gdb) x/i $rip
=> 0x7ff73c731472 <main.main_Next+2>:    shr    edx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731475     <main.main_Next+5>
  rbx 0x540              1344                   r9  0x5ff840           6289472              * eflags 0x207              [ CF PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0xa                10                     r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `edx` 7 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0101 0100 0000 before = 13440000 0000 0000 0000 0000 0000 0000 1010 after = 10`
- **Registers:**  `rdx` was `0x540` and is now `0xa`. `rip` was `0x7ff73c731472` and is now `0x7ff73c731475`. The instruction is 3 bytes long (`c1 ea 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 79, line 60: `and edx, 1`

*keep only this bit*

```text
(gdb) x/i $rip
=> 0x7ff73c731475 <main.main_Next+5>:    and    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731478     <main.main_Next+8>
  rbx 0x540              1344                   r9  0x5ff840           6289472              * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 1010 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rdx` was `0xa` and is now `0x0`. `rip` was `0x7ff73c731475` and is now `0x7ff73c731478`. The instruction is 3 bytes long (`83 e2 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 79, line 61: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff73c731478 <main.main_Next+8>:    lea    rcx,[rip+0x1b88]        # 0x7ff73c733007 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c73147f     <main.main_Next+15>
  rbx 0x540              1344                   r9  0x5ff840           6289472                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff73c733007     140699847831559        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73c733007` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff73c733007`. `rip` was `0x7ff73c731478` and is now `0x7ff73c73147f`. The instruction is 7 bytes long (`48 8d 0d 88 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 79, line 62: `call printf`

*show the bit*

```text
(gdb) x/i $rip
=> 0x7ff73c73147f <main.main_Next+15>:    call   0x7ff73c732600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731484     <main.main_Next+20>
  rbx 0x540              1344                   r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff73c733007` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff73c73147f` and is now `0x7ff73c731484`. The instruction is 5 bytes long (`e8 7c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 79, line 63: `shl ebx, 1`

*move all bits to the left*

```text
(gdb) x/i $rip
=> 0x7ff73c731484 <main.main_Next+20>:    shl    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731486     <main.main_Next+22>
* rbx 0xa80              2688                   r9  0x5ff840           6289472              * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0101 0100 0000 before = 13440000 0000 0000 0000 0000 1010 1000 0000 after = 2688`
- **Registers:**  `rbx` was `0x540` and is now `0xa80`. `rip` was `0x7ff73c731484` and is now `0x7ff73c731486`. The instruction is 2 bytes long (`d1 e3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 79, line 64: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff73c731486 <main.main_Next+22>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731489     <main.main_Next+25>
  rbx 0xa80              2688                   r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x7ff73c731486` and is now `0x7ff73c731489`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 79, line 65: `jnz .main_Next`

*repeat for all bits*

```text
(gdb) x/i $rip
=> 0x7ff73c731489 <main.main_Next+25>:    jne    0x7ff73c731470 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731470     <main.main_Next>
  rbx 0xa80              2688                   r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff73c731489` and is now `0x7ff73c731470`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 79, line 58: `mov edx, ebx`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff73c731470 <main.main_Next>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731472     <main.main_Next+2>
  rbx 0xa80              2688                   r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0xa80              2688                   r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 2688 (in hex `0xa80`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xa80`. `rip` was `0x7ff73c731470` and is now `0x7ff73c731472`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 79, line 59: `shr edx, 7`

*move the highest bit down*

```text
(gdb) x/i $rip
=> 0x7ff73c731472 <main.main_Next+2>:    shr    edx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731475     <main.main_Next+5>
  rbx 0xa80              2688                   r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x15               21                     r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `edx` 7 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 1010 1000 0000 before = 26880000 0000 0000 0000 0000 0000 0001 0101 after = 21`
- **Registers:**  `rdx` was `0xa80` and is now `0x15`. `rip` was `0x7ff73c731472` and is now `0x7ff73c731475`. The instruction is 3 bytes long (`c1 ea 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 79, line 60: `and edx, 1`

*keep only this bit*

```text
(gdb) x/i $rip
=> 0x7ff73c731475 <main.main_Next+5>:    and    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731478     <main.main_Next+8>
  rbx 0xa80              2688                   r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0001 0101 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rdx` was `0x15` and is now `0x1`. `rip` was `0x7ff73c731475` and is now `0x7ff73c731478`. The instruction is 3 bytes long (`83 e2 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 79, line 61: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff73c731478 <main.main_Next+8>:    lea    rcx,[rip+0x1b88]        # 0x7ff73c733007 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c73147f     <main.main_Next+15>
  rbx 0xa80              2688                   r9  0x5ff840           6289472                eflags 0x202              [ IF ]
* rcx 0x7ff73c733007     140699847831559        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73c733007` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff73c733007`. `rip` was `0x7ff73c731478` and is now `0x7ff73c73147f`. The instruction is 7 bytes long (`48 8d 0d 88 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 79, line 62: `call printf`

*show the bit*

```text
(gdb) x/i $rip
=> 0x7ff73c73147f <main.main_Next+15>:    call   0x7ff73c732600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731484     <main.main_Next+20>
  rbx 0xa80              2688                   r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff73c733007` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `rip` was `0x7ff73c73147f` and is now `0x7ff73c731484`. The instruction is 5 bytes long (`e8 7c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 79, line 63: `shl ebx, 1`

*move all bits to the left*

```text
(gdb) x/i $rip
=> 0x7ff73c731484 <main.main_Next+20>:    shl    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731486     <main.main_Next+22>
* rbx 0x1500             5376                   r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 1010 1000 0000 before = 26880000 0000 0000 0000 0001 0101 0000 0000 after = 5376`
- **Registers:**  `rbx` was `0xa80` and is now `0x1500`. `rip` was `0x7ff73c731484` and is now `0x7ff73c731486`. The instruction is 2 bytes long (`d1 e3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 79, line 64: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff73c731486 <main.main_Next+22>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731489     <main.main_Next+25>
  rbx 0x1500             5376                   r9  0x5ff840           6289472              * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x7ff73c731486` and is now `0x7ff73c731489`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 79, line 65: `jnz .main_Next`

*repeat for all bits*

```text
(gdb) x/i $rip
=> 0x7ff73c731489 <main.main_Next+25>:    jne    0x7ff73c731470 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731470     <main.main_Next>
  rbx 0x1500             5376                   r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff73c731489` and is now `0x7ff73c731470`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 79, line 58: `mov edx, ebx`

*copy the number*

```text
(gdb) x/i $rip
=> 0x7ff73c731470 <main.main_Next>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731472     <main.main_Next+2>
  rbx 0x1500             5376                   r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1500             5376                   r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 5376 (in hex `0x1500`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1500`. `rip` was `0x7ff73c731470` and is now `0x7ff73c731472`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 79, line 59: `shr edx, 7`

*move the highest bit down*

```text
(gdb) x/i $rip
=> 0x7ff73c731472 <main.main_Next+2>:    shr    edx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731475     <main.main_Next+5>
  rbx 0x1500             5376                   r9  0x5ff840           6289472                eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x2a               42                     r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `edx` 7 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0001 0101 0000 0000 before = 53760000 0000 0000 0000 0000 0000 0010 1010 after = 42`
- **Registers:**  `rdx` was `0x1500` and is now `0x2a`. `rip` was `0x7ff73c731472` and is now `0x7ff73c731475`. The instruction is 3 bytes long (`c1 ea 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 79, line 60: `and edx, 1`

*keep only this bit*

```text
(gdb) x/i $rip
=> 0x7ff73c731475 <main.main_Next+5>:    and    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731478     <main.main_Next+8>
  rbx 0x1500             5376                   r9  0x5ff840           6289472              * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0010 1010 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rdx` was `0x2a` and is now `0x0`. `rip` was `0x7ff73c731475` and is now `0x7ff73c731478`. The instruction is 3 bytes long (`83 e2 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 79, line 61: `lea rcx, [Text_Bit]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff73c731478 <main.main_Next+8>:    lea    rcx,[rip+0x1b88]        # 0x7ff73c733007 <Text_Bit>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c73147f     <main.main_Next+15>
  rbx 0x1500             5376                   r9  0x5ff840           6289472                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff73c733007     140699847831559        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73c733007` goes into `rcx`. This is the address of `Text_Bit`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff73c733007`. `rip` was `0x7ff73c731478` and is now `0x7ff73c73147f`. The instruction is 7 bytes long (`48 8d 0d 88 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 79, line 62: `call printf`

*show the bit*

```text
(gdb) x/i $rip
=> 0x7ff73c73147f <main.main_Next+15>:    call   0x7ff73c732600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731484     <main.main_Next+20>
  rbx 0x1500             5376                   r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff73c733007` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff73c73147f` and is now `0x7ff73c731484`. The instruction is 5 bytes long (`e8 7c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 70 of 79, line 63: `shl ebx, 1`

*move all bits to the left*

```text
(gdb) x/i $rip
=> 0x7ff73c731484 <main.main_Next+20>:    shl    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731486     <main.main_Next+22>
* rbx 0x2a00             10752                  r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0001 0101 0000 0000 before = 53760000 0000 0000 0000 0010 1010 0000 0000 after = 10752`
- **Registers:**  `rbx` was `0x1500` and is now `0x2a00`. `rip` was `0x7ff73c731484` and is now `0x7ff73c731486`. The instruction is 2 bytes long (`d1 e3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 79, line 64: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff73c731486 <main.main_Next+22>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731489     <main.main_Next+25>
  rbx 0x2a00             10752                  r9  0x5ff840           6289472              * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff73c731486` and is now `0x7ff73c731489`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 79, line 65: `jnz .main_Next`

*repeat for all bits*

```text
(gdb) x/i $rip
=> 0x7ff73c731489 <main.main_Next+25>:    jne    0x7ff73c731470 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c73148b     <main.main_Next+27>
  rbx 0x2a00             10752                  r9  0x5ff840           6289472                eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff73c731489` and is now `0x7ff73c73148b`. The instruction is 2 bytes long (`75 e5`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 79, line 66: `lea rcx, [Text_End]`

*load address of the new line*

```text
(gdb) x/i $rip
=> 0x7ff73c73148b <main.main_Next+27>:    lea    rcx,[rip+0x1b78]        # 0x7ff73c73300a <Text_End>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731492     <main.main_Next+34>
  rbx 0x2a00             10752                  r9  0x5ff840           6289472                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff73c73300a     140699847831562        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73c73300a` goes into `rcx`. This is the address of `Text_End`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff73c73300a`. `rip` was `0x7ff73c73148b` and is now `0x7ff73c731492`. The instruction is 7 bytes long (`48 8d 0d 78 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 79, line 67: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff73c731492 <main.main_Next+34>:    call   0x7ff73c732600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731497     <main.main_Pop_Regi…
  rbx 0x2a00             10752                * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x10ef78           1109880                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff73c73300a` and is now `0x5ffda0`. `r9` was `0x5ff840` and is now `0x2042`. `r10` was `0x5ffa6f` and is now `0x10ef78`. `rip` was `0x7ff73c731492` and is now `0x7ff73c731497`. The instruction is 5 bytes long (`e8 69 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 79, line 69: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff73c731497 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c731499     <main.main_Pop_Regi…
  rbx 0x2a00             10752                  r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x10ef78           1109880                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73c737040    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x00000000005ff840
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff73c731497` and is now `0x7ff73c731499`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 79, line 70: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff73c731499 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c73149d     <main.main_Pop_Regi…
  rbx 0x2a00             10752                  r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x10ef78           1109880                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff73c737040
0x5ffe88:    0x00007ff73c7310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73c7314b0    0x00000000005ffedc
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff73c731499` and is now `0x7ff73c73149d`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 77 of 79, line 71: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff73c73149d <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c73149f     <main.main_Pop_Regi…
  rbx 0x2a00             10752                  r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x10ef78           1109880                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff73c737040    0x00007ff73c7310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73c7314b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff73c73149d` and is now `0x7ff73c73149f`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 78 of 79, line 72: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff73c73149f <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c7314a0     <main.main_Pop_Regi…
* rbx 0x7ff73c737040     140699847848000        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x10ef78           1109880                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff73c7310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73c7314b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff73c737040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x2a00` and is now `0x7ff73c737040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff73c73149f` and is now `0x7ff73c7314a0`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 73 3c f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 79 of 79, line 73: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff73c7314a0 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73c7310c9     <__tmainCRTStartup+…
  rbx 0x7ff73c737040     140699847848000        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x10ef78           1109880                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10def0           1105648                es     0x2b               43
  rbp 0x7ff73c737048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x10de70           1105520                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73c7314b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/12xb 0x7ff73c733000
0x7ff73c733000 <__data_start__>:    0x25    0x64    0x20    0x69    0x73    0x20    0x00    0x25
0x7ff73c733008 <Text_Bit+1>:    0x64    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff73c7310c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff73c7314a0` and is now `0x7ff73c7310c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 73 3c f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

[Back to Week 3](WEEK003.md)
