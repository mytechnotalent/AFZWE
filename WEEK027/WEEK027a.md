# Week 27a: Every Line and Every Step in GDB

This is the second notebook of [Week 27](WEEK027.md), *Dividing: div, idiv, Remainders and Division by Zero*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 26a](../WEEK026/WEEK026a.md) has stopped. There you also find the source code of `wide`, and the way into `gdb`.

#### Step 20 of 20, line 71: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7aa3514a3 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7aa3510c9     <__tmainCRTStartup+…
  rbx 0x7ff7aa357040     140701689278528        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa75           6290037                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7adee0           8052448                es     0x2b               43
  rbp 0x7ff7aa357048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7ade60           8052320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7aa3514b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/54xb 0x7ff7aa353000
0x7ff7aa353000 <__data_start__>:    0x69    0x6d    0x75    0x6c    0x20    0x65    0x61    0x78
0x7ff7aa353008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x75    0x0a    0x00    0x6d
0x7ff7aa353010 <Text_Pair+1>:    0x75    0x6c    0x20    0x20    0x20    0x20    0x20    0x20
0x7ff7aa353018 <Text_Pair+9>:    0x20    0x20    0x25    0x30    0x38    0x58    0x20    0x25
0x7ff7aa353020 <Text_Pair+17>:    0x30    0x38    0x58    0x0a    0x00    0x69    0x6d    0x75
0x7ff7aa353028 <Text_Long+3>:    0x6c    0x20    0x72    0x61    0x78    0x20    0x20    0x20
0x7ff7aa353030 <Text_Long+11>:    0x25    0x6c    0x6c    0x75    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7aa3510c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7aa3514a3` and is now `0x7ff7aa3510c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 35 aa f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `clock.asm`: the source code

```nasm
;
; FILE: clock.asm
;
; DESCRIPTION:
; Turns seconds into hours, minutes and seconds.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

SECONDS                       equ 7384                          ; time to show
SIXTY                         equ 60                            ; seconds in a minute

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d:%02d:%02d", 10, 0                               ; line for a time

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Divides twice and uses what is left over.
;
; @details ebx keeps the seconds, r12d keeps the minutes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
.main_Seconds:
  mov       eax, SECONDS                                        ; load the time
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, SIXTY                                          ; load 60
  div       ecx                                                 ; divide, eax is minutes
  mov       ebx, edx                                            ; keep the seconds left over
.main_Minutes:
  xor       edx, edx                                            ; clear the upper half again
  div       ecx                                                 ; divide, eax is hours
  mov       r12d, edx                                           ; keep the minutes left over
.main_Show:
  mov       edx, eax                                            ; load the hours
  mov       r8d, r12d                                           ; load the minutes
  mov       r9d, ebx                                            ; load the seconds
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                   | **What it does**                                             |
| -------- | -------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`              | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`            | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`              | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `SECONDS equ 7384`         | It gives a number a name: `SECONDS` means `7384` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `SIXTY equ 60`             | It gives a number a name: `SIXTY` means `60` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`            | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Text:`                    | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 27       | `db "%d:%02d:%02d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 33       | `section .text`            | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 43       | `main:`                    | The function `main` begins here. What it does: Divides twice and uses what is left over. |
| 44       | `.main_Push_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 45       | `push rbx`                 | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 46       | `push r12`                 | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `sub rsp, 40`              | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 48       | `.main_Seconds:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Seconds`. |
| 49       | `mov eax, SECONDS`         | It puts the number `SECONDS` (that is 7384) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 50       | `xor edx, edx`             | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 51       | `mov ecx, SIXTY`           | It puts the number `SIXTY` (that is 60) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 52       | `div ecx`                  | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 53       | `mov ebx, edx`             | It copies the number in `edx` into `ebx`. `edx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 54       | `.main_Minutes:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Minutes`. |
| 55       | `xor edx, edx`             | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 56       | `div ecx`                  | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 57       | `mov r12d, edx`            | It copies the number in `edx` into `r12d`. `edx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 58       | `.main_Show:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 59       | `mov edx, eax`             | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 60       | `mov r8d, r12d`            | It copies the number in `r12d` into `r8d`. `r12d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 61       | `mov r9d, ebx`             | It copies the number in `ebx` into `r9d`. `ebx` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 62       | `lea rcx, [Text]`          | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `call printf`              | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 64       | `.main_Pop_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 65       | `xor eax, eax`             | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 66       | `add rsp, 40`              | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 67       | `pop r12`                  | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 68       | `pop rbx`                  | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 69       | `ret`                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `clock` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK027
PS> nasm -f win64 clock.asm
PS> gcc clock.obj -o clock.exe
PS> gdb -q .\clock.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6f6e61450 in main ()
(gdb) x/i $rip
=> 0x7ff6f6e61450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 27 clock
```

#### Step 1 of 21, line 45: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f6e67170     140698680979824        r8  0x7d6d70           8220016              * rip    0x7ff6f6e61451     <main+1>
  rbx 0x7ff6f6e67040     140698680979520        r9  0x7d2e38           8203832                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x8bd583c25079     153749154844793        cs     0x33               51
  rdx 0x7cdef0           8183536                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6f6e61490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6f6e67040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6f6e61450` and is now `0x7ff6f6e61451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 e6 f6 f6 7f 00 00`. As a number that is `0x7ff6f6e67040`.

#### Step 2 of 21, line 46: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f6e67170     140698680979824        r8  0x7d6d70           8220016              * rip    0x7ff6f6e61453     <main+3>
  rbx 0x7ff6f6e67040     140698680979520        r9  0x7d2e38           8203832                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x8bd583c25079     153749154844793        cs     0x33               51
  rdx 0x7cdef0           8183536                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6f6e67040
0x5ffe88:    0x00007ff6f6e610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6f6e61490    0x00000000005ffedc
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff6f6e61451` and is now `0x7ff6f6e61453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 21, line 47: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6f6e67170     140698680979824        r8  0x7d6d70           8220016              * rip    0x7ff6f6e61457     <main.main_Seconds>
  rbx 0x7ff6f6e67040     140698680979520        r9  0x7d2e38           8203832                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x8bd583c25079     153749154844793        cs     0x33               51
  rdx 0x7cdef0           8183536                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff6f6e61453` and is now `0x7ff6f6e61457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 21, line 49: `mov eax, SECONDS`

*load the time*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61457 <main.main_Seconds>:    mov    eax,0x1cd8
(gdb) stepi
(gdb) info registers
* rax 0x1cd8             7384                   r8  0x7d6d70           8220016              * rip    0x7ff6f6e6145c     <main.main_Seconds+…
  rbx 0x7ff6f6e67040     140698680979520        r9  0x7d2e38           8203832                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x8bd583c25079     153749154844793        cs     0x33               51
  rdx 0x7cdef0           8183536                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It puts the number 7384 (in hex `0x1cd8`) into `eax`. That fills 4 bytes. Before, `eax` held `0xf6e67170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6f6e67170` and is now `0x1cd8`. `rip` was `0x7ff6f6e61457` and is now `0x7ff6f6e6145c`. The instruction is 5 bytes long (`b8 d8 1c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 21, line 50: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff6f6e6145c <main.main_Seconds+5>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1cd8             7384                   r8  0x7d6d70           8220016              * rip    0x7ff6f6e6145e     <main.main_Seconds+…
  rbx 0x7ff6f6e67040     140698680979520        r9  0x7d2e38           8203832              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x8bd583c25079     153749154844793        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 8183536 (in hex `0x7cdef0`).
- **Registers:**  `rdx` was `0x7cdef0` and is now `0x0`. `rip` was `0x7ff6f6e6145c` and is now `0x7ff6f6e6145e`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 21, line 51: `mov ecx, SIXTY`

*load 60*

```text
(gdb) x/i $rip
=> 0x7ff6f6e6145e <main.main_Seconds+7>:    mov    ecx,0x3c
(gdb) stepi
[New Thread 3296.0x35a0]
(gdb) info registers
  rax 0x1cd8             7384                   r8  0x7d6d70           8220016              * rip    0x7ff6f6e61463     <main.main_Seconds+…
  rbx 0x7ff6f6e67040     140698680979520        r9  0x7d2e38           8203832                eflags 0x246              [ PF ZF IF ]
* rcx 0x3c               60                     r10 0x8bd583c25079     153749154844793        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x3c`. `rip` was `0x7ff6f6e6145e` and is now `0x7ff6f6e61463`. The instruction is 5 bytes long (`b9 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 21, line 52: `div ecx`

*divide, eax is minutes*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61463 <main.main_Seconds+12>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x7b               123                    r8  0x7d6d70           8220016              * rip    0x7ff6f6e61465     <main.main_Seconds+…
  rbx 0x7ff6f6e67040     140698680979520        r9  0x7d2e38           8203832                eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x8bd583c25079     153749154844793        cs     0x33               51
* rdx 0x4                4                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 7384. It is divided by `ecx`, which is 60. Division gives two results: 7384 : 60 = 123, remainder 4. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x1cd8` and is now `0x7b`. `rdx` was `0x0` and is now `0x4`. `rip` was `0x7ff6f6e61463` and is now `0x7ff6f6e61465`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 21, line 53: `mov ebx, edx`

*keep the seconds left over*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61465 <main.main_Seconds+14>:    mov    ebx,edx
(gdb) stepi
(gdb) info registers
  rax 0x7b               123                    r8  0x7d6d70           8220016              * rip    0x7ff6f6e61467     <main.main_Minutes>
* rbx 0x4                4                      r9  0x7d2e38           8203832                eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x8bd583c25079     153749154844793        cs     0x33               51
  rdx 0x4                4                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ebx`. The number is `4`. Before, `ebx` held `0xf6e67040`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff6f6e67040` and is now `0x4`. `rip` was `0x7ff6f6e61465` and is now `0x7ff6f6e61467`. The instruction is 2 bytes long (`89 d3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 21, line 55: `xor edx, edx`

*clear the upper half again*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61467 <main.main_Minutes>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x7b               123                    r8  0x7d6d70           8220016              * rip    0x7ff6f6e61469     <main.main_Minutes+…
  rbx 0x4                4                      r9  0x7d2e38           8203832                eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x8bd583c25079     153749154844793        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `4`.
- **Registers:**  `rdx` was `0x4` and is now `0x0`. `rip` was `0x7ff6f6e61467` and is now `0x7ff6f6e61469`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 21, line 56: `div ecx`

*divide, eax is hours*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61469 <main.main_Minutes+2>:    div    ecx
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x7d6d70           8220016              * rip    0x7ff6f6e6146b     <main.main_Minutes+…
  rbx 0x4                4                      r9  0x7d2e38           8203832                eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x8bd583c25079     153749154844793        cs     0x33               51
* rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 123. It is divided by `ecx`, which is 60. Division gives two results: 123 : 60 = 2, remainder 3. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x7b` and is now `0x2`. `rdx` was `0x0` and is now `0x3`. `rip` was `0x7ff6f6e61469` and is now `0x7ff6f6e6146b`. The instruction is 2 bytes long (`f7 f1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 21, line 57: `mov r12d, edx`

*keep the minutes left over*

```text
(gdb) x/i $rip
=> 0x7ff6f6e6146b <main.main_Minutes+4>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7d6d70           8220016              * rip    0x7ff6f6e6146e     <main.main_Show>
  rbx 0x4                4                      r9  0x7d2e38           8203832                eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x8bd583c25079     153749154844793        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is `3`. Before, `r12d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x3`. `rip` was `0x7ff6f6e6146b` and is now `0x7ff6f6e6146e`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 21, line 59: `mov edx, eax`

*load the hours*

```text
(gdb) x/i $rip
=> 0x7ff6f6e6146e <main.main_Show>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x7d6d70           8220016              * rip    0x7ff6f6e61470     <main.main_Show+2>
  rbx 0x4                4                      r9  0x7d2e38           8203832                eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x8bd583c25079     153749154844793        cs     0x33               51
* rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `2`. Before, `edx` held `3`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x3` and is now `0x2`. `rip` was `0x7ff6f6e6146e` and is now `0x7ff6f6e61470`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 21, line 60: `mov r8d, r12d`

*load the minutes*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61470 <main.main_Show+2>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x2                2                    * r8  0x3                3                    * rip    0x7ff6f6e61473     <main.main_Show+5>
  rbx 0x4                4                      r9  0x7d2e38           8203832                eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x8bd583c25079     153749154844793        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `3`. Before, `r8d` held `0x7d6d70`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7d6d70` and is now `0x3`. `rip` was `0x7ff6f6e61470` and is now `0x7ff6f6e61473`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 21, line 61: `mov r9d, ebx`

*load the seconds*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61473 <main.main_Show+5>:    mov    r9d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x3                3                    * rip    0x7ff6f6e61476     <main.main_Show+8>
  rbx 0x4                4                    * r9  0x4                4                      eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x8bd583c25079     153749154844793        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r9d`. The number is `4`. Before, `r9d` held `0x7d2e38`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x7d2e38` and is now `0x4`. `rip` was `0x7ff6f6e61473` and is now `0x7ff6f6e61476`. The instruction is 3 bytes long (`41 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 21, line 62: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61476 <main.main_Show+8>:    lea    rcx,[rip+0x1b83]        # 0x7ff6f6e63000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r8  0x3                3                    * rip    0x7ff6f6e6147d     <main.main_Show+15>
  rbx 0x4                4                      r9  0x4                4                      eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff6f6e63000     140698680963072        r10 0x8bd583c25079     153749154844793        cs     0x33               51
  rdx 0x2                2                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6f6e63000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff6f6e63000`. `rip` was `0x7ff6f6e61476` and is now `0x7ff6f6e6147d`. The instruction is 7 bytes long (`48 8d 0d 83 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 21, line 63: `call printf`

*show them*

```text
(gdb) x/i $rip
=> 0x7ff6f6e6147d <main.main_Show+15>:    call   0x7ff6f6e625e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x8                8                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f6e61482     <main.main_Pop_Regi…
  rbx 0x4                4                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000002
0x5ffe60:    0x0000000000000003    0x0000000000000004
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2` and is now `0x8`. `rcx` was `0x7ff6f6e63000` and is now `0x5ffda0`. `rdx` was `0x2` and is now `0x10000`. `r8` was `0x3` and is now `0x7ffffffffffffffc`. `r9` was `0x4` and is now `0x2042`. `r10` was `0x8bd583c25079` and is now `0x5ffa6f`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff6f6e6147d` and is now `0x7ff6f6e61482`. The instruction is 5 bytes long (`e8 5e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 21, line 65: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61482 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f6e61484     <main.main_Pop_Regi…
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6f6e67040    0x0000000000000002
0x5ffe60:    0x0000000000000003    0x0000000000000004
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `8`.
- **Registers:**  `rax` was `0x8` and is now `0x0`. `rip` was `0x7ff6f6e61482` and is now `0x7ff6f6e61484`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 21, line 66: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61484 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f6e61488     <main.main_Pop_Regi…
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6f6e67040
0x5ffe88:    0x00007ff6f6e610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6f6e61490    0x00000000005ffedc
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff6f6e61484` and is now `0x7ff6f6e61488`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 19 of 21, line 67: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f6e61488 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f6e6148a     <main.main_Pop_Regi…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6f6e67040    0x00007ff6f6e610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6f6e61490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x3` and is now `0x1`. `rip` was `0x7ff6f6e61488` and is now `0x7ff6f6e6148a`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 20 of 21, line 68: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6f6e6148a <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f6e6148b     <main.main_Pop_Regi…
* rbx 0x7ff6f6e67040     140698680979520        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6f6e610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6f6e61490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6f6e67040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x4` and is now `0x7ff6f6e67040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6f6e6148a` and is now `0x7ff6f6e6148b`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 e6 f6 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 21 of 21, line 69: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6f6e6148b <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6f6e610c9     <__tmainCRTStartup+…
  rbx 0x7ff6f6e67040     140698680979520        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cdef0           8183536                es     0x2b               43
  rbp 0x7ff6f6e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7cde70           8183408                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6f6e61490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/14xb 0x7ff6f6e63000
0x7ff6f6e63000 <__data_start__>:    0x25    0x64    0x3a    0x25    0x30    0x32    0x64    0x3a
0x7ff6f6e63008 <__data_start__+8>:    0x25    0x30    0x32    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6f6e610c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6f6e6148b` and is now `0x7ff6f6e610c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 e6 f6 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 20 to 20 of the 20 steps of `wide`.** You find all of them in the extra book [20-multiply.pdf](../textbook/steps/20-multiply.pdf).

---

## More Programs

The extra book [20-multiply.pdf](../textbook/steps/20-multiply.pdf) shows the steps of the other programs of this chapter, too: `broken` (7), `change` (12), `crash` (4), `digits` (11), `fixed` (9), `gaps` (5), `order` (6), `seconds` (4), `tile` (11), `trace` (10).

[Back to Week 27](WEEK027.md)
