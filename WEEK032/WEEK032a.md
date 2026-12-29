# Week 32a: Every Line and Every Step in GDB

This is the second notebook of [Week 32](WEEK032.md), *Loops: Counting Up, Counting Down and Loops Inside Loops*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `count.asm`: the source code

```nasm
;
; FILE: count.asm
;
; DESCRIPTION:
; Counts from 1 to 5.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LAST                          equ 5                             ; last number

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "round %d", 10, 0                                   ; line for one round

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows one line for each number.
;
; @details ebx is the counter. printf leaves it alone.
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
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the counter
  call      printf                                              ; show it
  inc       ebx                                                 ; count
  cmp       ebx, LAST                                           ; compare with the last number
  jle       .main_Next                                          ; repeat until all are shown
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 12       | `default rel`           | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`         | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`           | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `LAST equ 5`            | It gives a number a name: `LAST` means `5` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`         | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Text:`                 | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "round %d", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`         | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `main:`                 | The function `main` begins here. What it does: Shows one line for each number. |
| 43       | `.main_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 44       | `push rbx`              | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 45       | `sub rsp, 32`           | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 46       | `mov ebx, 1`            | It puts the number 1 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 47       | `.main_Next:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 48       | `lea rcx, [Text]`       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 49       | `mov edx, ebx`          | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 50       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 51       | `inc ebx`               | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 52       | `cmp ebx, LAST`         | It compares the number in `ebx` (4 bytes) with the number `LAST` (that is 5). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 53       | `jle .main_Next`        | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 54       | `.main_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 55       | `xor eax, eax`          | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 56       | `add rsp, 32`           | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 57       | `pop rbx`               | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 58       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `count` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK032
PS> nasm -f win64 count.asm
PS> gcc count.obj -o count.exe
PS> gdb -q .\count.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff789a01450 in main ()
(gdb) x/i $rip
=> 0x7ff789a01450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 32 count
```

#### Step 1 of 37, line 44: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff789a01450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff789a07170     140701142643056        r8  0x7271a0           7500192              * rip    0x7ff789a01451     <main+1>
  rbx 0x7ff789a07040     140701142642752        r9  0x723698           7485080                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x85abf2d3ffc1     146973559881665        cs     0x33               51
  rdx 0x71ded0           7462608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff789a01480
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff789a07040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff789a01450` and is now `0x7ff789a01451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 a0 89 f7 7f 00 00`. As a number that is `0x7ff789a07040`.

#### Step 2 of 37, line 45: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff789a01451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff789a07170     140701142643056        r8  0x7271a0           7500192              * rip    0x7ff789a01455     <main+5>
  rbx 0x7ff789a07040     140701142642752        r9  0x723698           7485080                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x85abf2d3ffc1     146973559881665        cs     0x33               51
  rdx 0x71ded0           7462608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff789a07040
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff789a01451` and is now `0x7ff789a01455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 37, line 46: `mov ebx, 1`

*begin with 1*

```text
(gdb) x/i $rip
=> 0x7ff789a01455 <main+5>:    mov    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ff789a07170     140701142643056        r8  0x7271a0           7500192              * rip    0x7ff789a0145a     <main.main_Next>
* rbx 0x1                1                      r9  0x723698           7485080                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x85abf2d3ffc1     146973559881665        cs     0x33               51
  rdx 0x71ded0           7462608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff789a07040
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It puts the number `1` into `ebx`. That fills 4 bytes. Before, `ebx` held `0x89a07040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff789a07040` and is now `0x1`. `rip` was `0x7ff789a01455` and is now `0x7ff789a0145a`. The instruction is 5 bytes long (`bb 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 37, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff789a0145a <main.main_Next>:    lea    rcx,[rip+0x1b9f]        # 0x7ff789a03000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff789a07170     140701142643056        r8  0x7271a0           7500192              * rip    0x7ff789a01461     <main.main_Next+7>
  rbx 0x1                1                      r9  0x723698           7485080                eflags 0x206              [ PF IF ]
* rcx 0x7ff789a03000     140701142626304        r10 0x85abf2d3ffc1     146973559881665        cs     0x33               51
  rdx 0x71ded0           7462608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff789a07040
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff789a03000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff789a03000`. `rip` was `0x7ff789a0145a` and is now `0x7ff789a01461`. The instruction is 7 bytes long (`48 8d 0d 9f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 37, line 49: `mov edx, ebx`

*load the counter*

```text
(gdb) x/i $rip
=> 0x7ff789a01461 <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff789a07170     140701142643056        r8  0x7271a0           7500192              * rip    0x7ff789a01463     <main.main_Next+9>
  rbx 0x1                1                      r9  0x723698           7485080                eflags 0x206              [ PF IF ]
  rcx 0x7ff789a03000     140701142626304        r10 0x85abf2d3ffc1     146973559881665        cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff789a07040
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `1`. Before, `edx` held `0x71ded0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x71ded0` and is now `0x1`. `rip` was `0x7ff789a01461` and is now `0x7ff789a01463`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 37, line 50: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff789a01463 <main.main_Next+9>:    call   0x7ff789a025c0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x8                8                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01468     <main.main_Next+14>
  rbx 0x1                1                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x00000000007271a0    0x0000000000723698
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff789a07170` and is now `0x8`. `rcx` was `0x7ff789a03000` and is now `0x5ffdb0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x7271a0` and is now `0x7ffffffffffffffc`. `r9` was `0x723698` and is now `0x2042`. `r10` was `0x85abf2d3ffc1` and is now `0x5ffa7f`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff789a01463` and is now `0x7ff789a01468`. The instruction is 5 bytes long (`e8 58 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 37, line 51: `inc ebx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff789a01468 <main.main_Next+14>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0146a     <main.main_Next+16>
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x00000000007271a0    0x0000000000723698
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff789a01468` and is now `0x7ff789a0146a`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 37, line 52: `cmp ebx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff789a0146a <main.main_Next+16>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0146d     <main.main_Next+19>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x00000000007271a0    0x0000000000723698
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `5`. Secretly it subtracts: 2 − 5 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff789a0146a` and is now `0x7ff789a0146d`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 37, line 53: `jle .main_Next`

*repeat until all are shown*

```text
(gdb) x/i $rip
=> 0x7ff789a0146d <main.main_Next+19>:    jle    0x7ff789a0145a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0145a     <main.main_Next>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x00000000007271a0    0x0000000000723698
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff789a0146d` and is now `0x7ff789a0145a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 37, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff789a0145a <main.main_Next>:    lea    rcx,[rip+0x1b9f]        # 0x7ff789a03000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01461     <main.main_Next+7>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff789a03000     140701142626304        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x00000000007271a0    0x0000000000723698
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff789a03000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff789a03000`. `rip` was `0x7ff789a0145a` and is now `0x7ff789a01461`. The instruction is 7 bytes long (`48 8d 0d 9f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 37, line 49: `mov edx, ebx`

*load the counter*

```text
(gdb) x/i $rip
=> 0x7ff789a01461 <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01463     <main.main_Next+9>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff789a03000     140701142626304        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x00000000007271a0    0x0000000000723698
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `2`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff789a01461` and is now `0x7ff789a01463`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 37, line 50: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff789a01463 <main.main_Next+9>:    call   0x7ff789a025c0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01468     <main.main_Next+14>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff789a03000` and is now `0x5ffdb0`. `rdx` was `0x2` and is now `0x10000`. `rip` was `0x7ff789a01463` and is now `0x7ff789a01468`. The instruction is 5 bytes long (`e8 58 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 37, line 51: `inc ebx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff789a01468 <main.main_Next+14>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0146a     <main.main_Next+16>
* rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x7ff789a01468` and is now `0x7ff789a0146a`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 37, line 52: `cmp ebx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff789a0146a <main.main_Next+16>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0146d     <main.main_Next+19>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff789a0146a` and is now `0x7ff789a0146d`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 37, line 53: `jle .main_Next`

*repeat until all are shown*

```text
(gdb) x/i $rip
=> 0x7ff789a0146d <main.main_Next+19>:    jle    0x7ff789a0145a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0145a     <main.main_Next>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff789a0146d` and is now `0x7ff789a0145a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 37, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff789a0145a <main.main_Next>:    lea    rcx,[rip+0x1b9f]        # 0x7ff789a03000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01461     <main.main_Next+7>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff789a03000     140701142626304        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff789a03000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff789a03000`. `rip` was `0x7ff789a0145a` and is now `0x7ff789a01461`. The instruction is 7 bytes long (`48 8d 0d 9f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 37, line 49: `mov edx, ebx`

*load the counter*

```text
(gdb) x/i $rip
=> 0x7ff789a01461 <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01463     <main.main_Next+9>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff789a03000     140701142626304        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `3`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3`. `rip` was `0x7ff789a01461` and is now `0x7ff789a01463`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 37, line 50: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff789a01463 <main.main_Next+9>:    call   0x7ff789a025c0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01468     <main.main_Next+14>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff789a03000` and is now `0x5ffdb0`. `rdx` was `0x3` and is now `0x10000`. `rip` was `0x7ff789a01463` and is now `0x7ff789a01468`. The instruction is 5 bytes long (`e8 58 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 37, line 51: `inc ebx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff789a01468 <main.main_Next+14>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0146a     <main.main_Next+16>
* rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x7ff789a01468` and is now `0x7ff789a0146a`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 37, line 52: `cmp ebx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff789a0146a <main.main_Next+16>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0146d     <main.main_Next+19>
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `5`. Secretly it subtracts: 4 − 5 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff789a0146a` and is now `0x7ff789a0146d`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 37, line 53: `jle .main_Next`

*repeat until all are shown*

```text
(gdb) x/i $rip
=> 0x7ff789a0146d <main.main_Next+19>:    jle    0x7ff789a0145a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0145a     <main.main_Next>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff789a0146d` and is now `0x7ff789a0145a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 37, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff789a0145a <main.main_Next>:    lea    rcx,[rip+0x1b9f]        # 0x7ff789a03000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01461     <main.main_Next+7>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff789a03000     140701142626304        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff789a03000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff789a03000`. `rip` was `0x7ff789a0145a` and is now `0x7ff789a01461`. The instruction is 7 bytes long (`48 8d 0d 9f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 37, line 49: `mov edx, ebx`

*load the counter*

```text
(gdb) x/i $rip
=> 0x7ff789a01461 <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01463     <main.main_Next+9>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff789a03000     140701142626304        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x4                4                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `4`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x4`. `rip` was `0x7ff789a01461` and is now `0x7ff789a01463`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 37, line 50: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff789a01463 <main.main_Next+9>:    call   0x7ff789a025c0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01468     <main.main_Next+14>
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff789a03000` and is now `0x5ffdb0`. `rdx` was `0x4` and is now `0x10000`. `rip` was `0x7ff789a01463` and is now `0x7ff789a01468`. The instruction is 5 bytes long (`e8 58 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 37, line 51: `inc ebx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff789a01468 <main.main_Next+14>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0146a     <main.main_Next+16>
* rbx 0x5                5                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `rbx` was `0x4` and is now `0x5`. `rip` was `0x7ff789a01468` and is now `0x7ff789a0146a`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 37, line 52: `cmp ebx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff789a0146a <main.main_Next+16>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0146d     <main.main_Next+19>
  rbx 0x5                5                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `5`, with the number `5`. Secretly it subtracts: 5 − 5 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff789a0146a` and is now `0x7ff789a0146d`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 37, line 53: `jle .main_Next`

*repeat until all are shown*

```text
(gdb) x/i $rip
=> 0x7ff789a0146d <main.main_Next+19>:    jle    0x7ff789a0145a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0145a     <main.main_Next>
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff789a0146d` and is now `0x7ff789a0145a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 37, line 48: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff789a0145a <main.main_Next>:    lea    rcx,[rip+0x1b9f]        # 0x7ff789a03000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01461     <main.main_Next+7>
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff789a03000     140701142626304        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff789a03000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff789a03000`. `rip` was `0x7ff789a0145a` and is now `0x7ff789a01461`. The instruction is 7 bytes long (`48 8d 0d 9f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 37, line 49: `mov edx, ebx`

*load the counter*

```text
(gdb) x/i $rip
=> 0x7ff789a01461 <main.main_Next+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01463     <main.main_Next+9>
  rbx 0x5                5                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff789a03000     140701142626304        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x5                5                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `5`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x5`. `rip` was `0x7ff789a01461` and is now `0x7ff789a01463`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 37, line 50: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff789a01463 <main.main_Next+9>:    call   0x7ff789a025c0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01468     <main.main_Next+14>
  rbx 0x5                5                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff789a03000` and is now `0x5ffdb0`. `rdx` was `0x5` and is now `0x10000`. `rip` was `0x7ff789a01463` and is now `0x7ff789a01468`. The instruction is 5 bytes long (`e8 58 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 37, line 51: `inc ebx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff789a01468 <main.main_Next+14>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0146a     <main.main_Next+16>
* rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `rbx` was `0x5` and is now `0x6`. `rip` was `0x7ff789a01468` and is now `0x7ff789a0146a`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 37, line 52: `cmp ebx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff789a0146a <main.main_Next+16>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0146d     <main.main_Next+19>
  rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `6`, with the number `5`. Secretly it subtracts: 6 − 5 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff789a0146a` and is now `0x7ff789a0146d`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 37, line 53: `jle .main_Next`

*repeat until all are shown*

```text
(gdb) x/i $rip
=> 0x7ff789a0146d <main.main_Next+19>:    jle    0x7ff789a0145a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a0146f     <main.main_Pop_Regi…
  rbx 0x6                6                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff789a0146d` and is now `0x7ff789a0146f`. The instruction is 2 bytes long (`7e eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 37, line 55: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff789a0146f <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01471     <main.main_Pop_Regi…
  rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `8`.
- **Registers:**  `rax` was `0x8` and is now `0x0`. `rip` was `0x7ff789a0146f` and is now `0x7ff789a01471`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 37, line 56: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff789a01471 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01475     <main.main_Pop_Regi…
  rbx 0x6                6                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff789a07040    0x00007ff789a010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff789a01480
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff789a01471` and is now `0x7ff789a01475`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 36 of 37, line 57: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff789a01475 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a01476     <main.main_Pop_Regi…
* rbx 0x7ff789a07040     140701142642752        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff789a010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff789a01480    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff789a07040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x6` and is now `0x7ff789a07040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff789a01475` and is now `0x7ff789a01476`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 a0 89 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 37 of 37, line 58: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff789a01476 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff789a010c9     <__tmainCRTStartup+…
  rbx 0x7ff789a07040     140701142642752        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x71ded0           7462608                es     0x2b               43
  rbp 0x7ff789a07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff789a01480
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/10xb 0x7ff789a03000
0x7ff789a03000 <__data_start__>:    0x72    0x6f    0x75    0x6e    0x64    0x20    0x25    0x64
0x7ff789a03008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff789a010c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff789a01476` and is now `0x7ff789a010c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 a0 89 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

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

global main                                                     ; let the linker see main

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 5 + 4 + 3 + 2 + 1.
;
; @details The counter runs down to 0.
;
; @param   None
; @retval  eax  the sum
;
main:
.main_Start:
  mov       eax, 0                                              ; nothing is added yet
  mov       ecx, 5                                              ; begin with 5
.main_Next:
  add       eax, ecx                                            ; add the counter
  dec       ecx                                                 ; count down
  jnz       .main_Next                                          ; repeat until it is 0
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 12       | `global main`    | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`  | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`          | The function `main` begins here. What it does: Adds 5 + 4 + 3 + 2 + 1. |
| 29       | `.main_Start:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `mov eax, 0`     | It puts the number 0 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 31       | `mov ecx, 5`     | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 32       | `.main_Next:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 33       | `add eax, ecx`   | It adds the number in `ecx` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 34       | `dec ecx`        | It subtracts 1 from `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 35       | `jnz .main_Next` | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 36       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `order` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK032
PS> nasm -f win64 order.asm
PS> gcc order.obj -o order.exe
PS> gdb -q .\order.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7a2291450 in main ()
(gdb) x/i $rip
=> 0x7ff7a2291450 <main>:    mov    eax,0x0
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 32 order
```

#### Step 1 of 18, line 30: `mov eax, 0`

*nothing is added yet*

```text
(gdb) x/i $rip
=> 0x7ff7a2291450 <main>:    mov    eax,0x0
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7c7190           8155536              * rip    0x7ff7a2291455     <main+5>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number `0` into `eax`. That fills 4 bytes. Before, `eax` held `0xa2297170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7a2297170` and is now `0x0`. `rip` was `0x7ff7a2291450` and is now `0x7ff7a2291455`. The instruction is 5 bytes long (`b8 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 18, line 31: `mov ecx, 5`

*begin with 5*

```text
(gdb) x/i $rip
=> 0x7ff7a2291455 <main+5>:    mov    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7c7190           8155536              * rip    0x7ff7a229145a     <main.main_Next>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x206              [ PF IF ]
* rcx 0x5                5                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number `5` into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x5`. `rip` was `0x7ff7a2291455` and is now `0x7ff7a229145a`. The instruction is 5 bytes long (`b9 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 18, line 33: `add eax, ecx`

*add the counter*

```text
(gdb) x/i $rip
=> 0x7ff7a229145a <main.main_Next>:    add    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r8  0x7c7190           8155536              * rip    0x7ff7a229145c     <main.main_Next+2>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `eax` held `0`. `ecx` holds `5`. The processor calculates 0 + 5 = 5 and puts the result into `eax`.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rip` was `0x7ff7a229145a` and is now `0x7ff7a229145c`. The instruction is 2 bytes long (`01 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 18, line 34: `dec ecx`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff7a229145c <main.main_Next+2>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7c7190           8155536              * rip    0x7ff7a229145e     <main.main_Next+4>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328              * eflags 0x202              [ IF ]
* rcx 0x4                4                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `ecx` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `rcx` was `0x5` and is now `0x4`. `rip` was `0x7ff7a229145c` and is now `0x7ff7a229145e`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 18, line 35: `jnz .main_Next`

*repeat until it is 0*

```text
(gdb) x/i $rip
=> 0x7ff7a229145e <main.main_Next+4>:    jne    0x7ff7a229145a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x7c7190           8155536              * rip    0x7ff7a229145a     <main.main_Next>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x202              [ IF ]
  rcx 0x4                4                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7a229145e` and is now `0x7ff7a229145a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 18, line 33: `add eax, ecx`

*add the counter*

```text
(gdb) x/i $rip
=> 0x7ff7a229145a <main.main_Next>:    add    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x9                9                      r8  0x7c7190           8155536              * rip    0x7ff7a229145c     <main.main_Next+2>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328              * eflags 0x206              [ PF IF ]
  rcx 0x4                4                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `eax` held `5`. `ecx` holds `4`. The processor calculates 5 + 4 = 9 and puts the result into `eax`.
- **Registers:**  `rax` was `0x5` and is now `0x9`. `rip` was `0x7ff7a229145a` and is now `0x7ff7a229145c`. The instruction is 2 bytes long (`01 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 18, line 34: `dec ecx`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff7a229145c <main.main_Next+2>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7c7190           8155536              * rip    0x7ff7a229145e     <main.main_Next+4>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x206              [ PF IF ]
* rcx 0x3                3                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `ecx` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `rcx` was `0x4` and is now `0x3`. `rip` was `0x7ff7a229145c` and is now `0x7ff7a229145e`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 18, line 35: `jnz .main_Next`

*repeat until it is 0*

```text
(gdb) x/i $rip
=> 0x7ff7a229145e <main.main_Next+4>:    jne    0x7ff7a229145a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r8  0x7c7190           8155536              * rip    0x7ff7a229145a     <main.main_Next>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7a229145e` and is now `0x7ff7a229145a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 18, line 33: `add eax, ecx`

*add the counter*

```text
(gdb) x/i $rip
=> 0x7ff7a229145a <main.main_Next>:    add    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0xc                12                     r8  0x7c7190           8155536              * rip    0x7ff7a229145c     <main.main_Next+2>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `eax` held `9`. `ecx` holds `3`. The processor calculates 9 + 3 = 12 and puts the result into `eax`.
- **Registers:**  `rax` was `0x9` and is now `0xc`. `rip` was `0x7ff7a229145a` and is now `0x7ff7a229145c`. The instruction is 2 bytes long (`01 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 18, line 34: `dec ecx`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff7a229145c <main.main_Next+2>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x7c7190           8155536              * rip    0x7ff7a229145e     <main.main_Next+4>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328              * eflags 0x202              [ IF ]
* rcx 0x2                2                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `ecx` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `rcx` was `0x3` and is now `0x2`. `rip` was `0x7ff7a229145c` and is now `0x7ff7a229145e`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 18, line 35: `jnz .main_Next`

*repeat until it is 0*

```text
(gdb) x/i $rip
=> 0x7ff7a229145e <main.main_Next+4>:    jne    0x7ff7a229145a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x7c7190           8155536              * rip    0x7ff7a229145a     <main.main_Next>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7a229145e` and is now `0x7ff7a229145a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 18, line 33: `add eax, ecx`

*add the counter*

```text
(gdb) x/i $rip
=> 0x7ff7a229145a <main.main_Next>:    add    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0xe                14                     r8  0x7c7190           8155536              * rip    0x7ff7a229145c     <main.main_Next+2>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x202              [ IF ]
  rcx 0x2                2                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `eax` held 12 (in hex `0xc`). `ecx` holds `2`. The processor calculates 12 + 2 = 14 and puts the result into `eax`.
- **Registers:**  `rax` was `0xc` and is now `0xe`. `rip` was `0x7ff7a229145a` and is now `0x7ff7a229145c`. The instruction is 2 bytes long (`01 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 18, line 34: `dec ecx`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff7a229145c <main.main_Next+2>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7c7190           8155536              * rip    0x7ff7a229145e     <main.main_Next+4>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `ecx` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `rcx` was `0x2` and is now `0x1`. `rip` was `0x7ff7a229145c` and is now `0x7ff7a229145e`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 18, line 35: `jnz .main_Next`

*repeat until it is 0*

```text
(gdb) x/i $rip
=> 0x7ff7a229145e <main.main_Next+4>:    jne    0x7ff7a229145a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7c7190           8155536              * rip    0x7ff7a229145a     <main.main_Next>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7a229145e` and is now `0x7ff7a229145a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 18, line 33: `add eax, ecx`

*add the counter*

```text
(gdb) x/i $rip
=> 0x7ff7a229145a <main.main_Next>:    add    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0xf                15                     r8  0x7c7190           8155536              * rip    0x7ff7a229145c     <main.main_Next+2>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `eax` held 14 (in hex `0xe`). `ecx` holds `1`. The processor calculates 14 + 1 = 15 and puts the result into `eax`.
- **Registers:**  `rax` was `0xe` and is now `0xf`. `rip` was `0x7ff7a229145a` and is now `0x7ff7a229145c`. The instruction is 2 bytes long (`01 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 18, line 34: `dec ecx`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff7a229145c <main.main_Next+2>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7c7190           8155536              * rip    0x7ff7a229145e     <main.main_Next+4>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328              * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `ecx` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff7a229145c` and is now `0x7ff7a229145e`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 18, line 35: `jnz .main_Next`

*repeat until it is 0*

```text
(gdb) x/i $rip
=> 0x7ff7a229145e <main.main_Next+4>:    jne    0x7ff7a229145a <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7c7190           8155536              * rip    0x7ff7a2291460     <main.main_Next+6>
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a22910c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a2291470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7a229145e` and is now `0x7ff7a2291460`. The instruction is 2 bytes long (`75 fa`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 18, line 36: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7a2291460 <main.main_Next+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7c7190           8155536              * rip    0x7ff7a22910c9     <__tmainCRTStartup+…
  rbx 0x7ff7a2297040     140701554274368        r9  0x7c3628           8140328                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1fef46d5ab98     35112546053016         cs     0x33               51
  rdx 0x7baf90           8105872                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7baf90           8105872                es     0x2b               43
  rbp 0x7ff7a2297048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7bde50           8117840                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a2291470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7a22910c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7a2291460` and is now `0x7ff7a22910c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 29 a2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `sum.asm`: the source code

```nasm
;
; FILE: sum.asm
;
; DESCRIPTION:
; Adds all numbers from 1 to 100.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

LAST                          equ 100                           ; last number

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "sum %d", 10, 0                                     ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds in a loop.
;
; @details ecx is the counter, edx is the sum so far.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 1                                              ; begin with 1
  mov       edx, 0                                              ; nothing is added yet
.main_Next:
  add       edx, ecx                                            ; add the counter to the sum
  inc       ecx                                                 ; count
  cmp       ecx, LAST                                           ; compare with the last number
  jle       .main_Next                                          ; repeat until all are added
.main_Show:
  mov       edx, edx                                            ; load the sum
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 12       | `default rel`           | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`         | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`           | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `LAST equ 100`          | It gives a number a name: `LAST` means `100` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`         | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Text:`                 | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "sum %d", 10, 0`    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`         | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `main:`                 | The function `main` begins here. What it does: Adds in a loop. |
| 43       | `.main_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 44       | `sub rsp, 40`           | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 45       | `mov ecx, 1`            | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 46       | `mov edx, 0`            | It puts the number 0 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 47       | `.main_Next:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 48       | `add edx, ecx`          | It adds the number in `ecx` to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 49       | `inc ecx`               | It adds 1 to `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 50       | `cmp ecx, LAST`         | It compares the number in `ecx` (4 bytes) with the number `LAST` (that is 100). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 51       | `jle .main_Next`        | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 52       | `.main_Show:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 53       | `mov edx, edx`          | It copies the number in `edx` into `edx`. `edx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 54       | `lea rcx, [Text]`       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 56       | `.main_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 57       | `xor eax, eax`          | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 58       | `add rsp, 40`           | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 59       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `sum` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK032
PS> nasm -f win64 sum.asm
PS> gcc sum.obj -o sum.exe
PS> gdb -q .\sum.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff738421450 in main ()
(gdb) x/i $rip
=> 0x7ff738421450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 32 sum
```

#### Step 1 of 409, line 44: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff738421450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421454     <main+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x69af90           6926224                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff738421450` and is now `0x7ff738421454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 409, line 45: `mov ecx, 1`

*begin with 1*

```text
(gdb) x/i $rip
=> 0x7ff738421454 <main+4>:    mov    ecx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421459     <main+9>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x69af90           6926224                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `ecx`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff738421454` and is now `0x7ff738421459`. The instruction is 5 bytes long (`b9 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 409, line 46: `mov edx, 0`

*nothing is added yet*

```text
(gdb) x/i $rip
=> 0x7ff738421459 <main+9>:    mov    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `edx`. That fills 4 bytes. Before, `edx` held `0x69af90`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x69af90` and is now `0x0`. `rip` was `0x7ff738421459` and is now `0x7ff73842145e`. The instruction is 5 bytes long (`ba 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held `0`. `ecx` holds `1`. The processor calculates 0 + 1 = 1 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x202              [ IF ]
* rcx 0x2                2                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rcx` was `0x1` and is now `0x2`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x2                2                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `2`, with the number 100 (in hex `0x64`). Secretly it subtracts: 2 − 100 = -98. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x293              [ CF AF SF IF ]
  rcx 0x2                2                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
  rcx 0x2                2                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held `1`. `ecx` holds `2`. The processor calculates 1 + 2 = 3 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x1` and is now `0x3`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
* rcx 0x3                3                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rcx` was `0x2` and is now `0x3`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x3                3                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `3`, with the number 100 (in hex `0x64`). Secretly it subtracts: 3 − 100 = -97. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x3                3                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held `3`. `ecx` holds `3`. The processor calculates 3 + 3 = 6 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x3` and is now `0x6`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
* rcx 0x4                4                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rcx` was `0x3` and is now `0x4`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x4                4                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `4`, with the number 100 (in hex `0x64`). Secretly it subtracts: 4 − 100 = -96. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x287              [ CF PF SF IF ]
  rcx 0x4                4                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
  rcx 0x4                4                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0xa                10                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held `6`. `ecx` holds `4`. The processor calculates 6 + 4 = 10 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x6` and is now `0xa`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
* rcx 0x5                5                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xa                10                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `rcx` was `0x4` and is now `0x5`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x283              [ CF SF IF ]
  rcx 0x5                5                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xa                10                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `5`, with the number 100 (in hex `0x64`). Secretly it subtracts: 5 − 100 = -95. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x283              [ CF SF IF ]
  rcx 0x5                5                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xa                10                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0xf                15                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 10 (in hex `0xa`). `ecx` holds `5`. The processor calculates 10 + 5 = 15 and puts the result into `edx`.
- **Registers:**  `rdx` was `0xa` and is now `0xf`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
* rcx 0x6                6                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xf                15                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `rcx` was `0x5` and is now `0x6`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x283              [ CF SF IF ]
  rcx 0x6                6                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xf                15                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `6`, with the number 100 (in hex `0x64`). Secretly it subtracts: 6 − 100 = -94. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x283              [ CF SF IF ]
  rcx 0x6                6                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xf                15                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x212              [ AF IF ]
  rcx 0x6                6                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x15               21                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 15 (in hex `0xf`). `ecx` holds `6`. The processor calculates 15 + 6 = 21 and puts the result into `edx`.
- **Registers:**  `rdx` was `0xf` and is now `0x15`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
* rcx 0x7                7                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x15               21                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `6`. `inc` adds 1, and now it holds `7`.
- **Registers:**  `rcx` was `0x6` and is now `0x7`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7                7                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x15               21                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `7`, with the number 100 (in hex `0x64`). Secretly it subtracts: 7 − 100 = -93. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x287              [ CF PF SF IF ]
  rcx 0x7                7                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x15               21                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
  rcx 0x7                7                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x1c               28                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 21 (in hex `0x15`). `ecx` holds `7`. The processor calculates 21 + 7 = 28 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x15` and is now `0x1c`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x202              [ IF ]
* rcx 0x8                8                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1c               28                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `7`. `inc` adds 1, and now it holds `8`.
- **Registers:**  `rcx` was `0x7` and is now `0x8`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x283              [ CF SF IF ]
  rcx 0x8                8                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1c               28                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `8`, with the number 100 (in hex `0x64`). Secretly it subtracts: 8 − 100 = -92. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x283              [ CF SF IF ]
  rcx 0x8                8                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1c               28                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x216              [ PF AF IF ]
  rcx 0x8                8                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x24               36                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 28 (in hex `0x1c`). `ecx` holds `8`. The processor calculates 28 + 8 = 36 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x1c` and is now `0x24`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
* rcx 0x9                9                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x24               36                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `8`. `inc` adds 1, and now it holds `9`.
- **Registers:**  `rcx` was `0x8` and is now `0x9`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x9                9                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x24               36                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `9`, with the number 100 (in hex `0x64`). Secretly it subtracts: 9 − 100 = -91. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x287              [ CF PF SF IF ]
  rcx 0x9                9                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x24               36                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
  rcx 0x9                9                      r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x2d               45                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 36 (in hex `0x24`). `ecx` holds `9`. The processor calculates 36 + 9 = 45 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x24` and is now `0x2d`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
* rcx 0xa                10                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x2d               45                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `9`. `inc` adds 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `rcx` was `0x9` and is now `0xa`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x287              [ CF PF SF IF ]
  rcx 0xa                10                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x2d               45                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 10 (in hex `0xa`), with the number 100 (in hex `0x64`). Secretly it subtracts: 10 − 100 = -90. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x287              [ CF PF SF IF ]
  rcx 0xa                10                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x2d               45                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x212              [ AF IF ]
  rcx 0xa                10                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x37               55                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 45 (in hex `0x2d`). `ecx` holds 10 (in hex `0xa`). The processor calculates 45 + 10 = 55 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x2d` and is now `0x37`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
* rcx 0xb                11                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x37               55                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 10 (in hex `0xa`). `inc` adds 1, and now it holds 11 (in hex `0xb`).
- **Registers:**  `rcx` was `0xa` and is now `0xb`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x283              [ CF SF IF ]
  rcx 0xb                11                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x37               55                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 11 (in hex `0xb`), with the number 100 (in hex `0x64`). Secretly it subtracts: 11 − 100 = -89. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x283              [ CF SF IF ]
  rcx 0xb                11                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x37               55                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x216              [ PF AF IF ]
  rcx 0xb                11                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x42               66                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 55 (in hex `0x37`). `ecx` holds 11 (in hex `0xb`). The processor calculates 55 + 11 = 66 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x37` and is now `0x42`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
* rcx 0xc                12                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x42               66                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 11 (in hex `0xb`). `inc` adds 1, and now it holds 12 (in hex `0xc`).
- **Registers:**  `rcx` was `0xb` and is now `0xc`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x283              [ CF SF IF ]
  rcx 0xc                12                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x42               66                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 12 (in hex `0xc`), with the number 100 (in hex `0x64`). Secretly it subtracts: 12 − 100 = -88. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x283              [ CF SF IF ]
  rcx 0xc                12                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x42               66                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
  rcx 0xc                12                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x4e               78                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 66 (in hex `0x42`). `ecx` holds 12 (in hex `0xc`). The processor calculates 66 + 12 = 78 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x42` and is now `0x4e`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
* rcx 0xd                13                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x4e               78                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 12 (in hex `0xc`). `inc` adds 1, and now it holds 13 (in hex `0xd`).
- **Registers:**  `rcx` was `0xc` and is now `0xd`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x287              [ CF PF SF IF ]
  rcx 0xd                13                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x4e               78                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 13 (in hex `0xd`), with the number 100 (in hex `0x64`). Secretly it subtracts: 13 − 100 = -87. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x287              [ CF PF SF IF ]
  rcx 0xd                13                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x4e               78                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x212              [ AF IF ]
  rcx 0xd                13                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x5b               91                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 78 (in hex `0x4e`). `ecx` holds 13 (in hex `0xd`). The processor calculates 78 + 13 = 91 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x4e` and is now `0x5b`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
* rcx 0xe                14                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x5b               91                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 13 (in hex `0xd`). `inc` adds 1, and now it holds 14 (in hex `0xe`).
- **Registers:**  `rcx` was `0xd` and is now `0xe`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x287              [ CF PF SF IF ]
  rcx 0xe                14                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x5b               91                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 14 (in hex `0xe`), with the number 100 (in hex `0x64`). Secretly it subtracts: 14 − 100 = -86. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x287              [ CF PF SF IF ]
  rcx 0xe                14                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x5b               91                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x216              [ PF AF IF ]
  rcx 0xe                14                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x69               105                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 91 (in hex `0x5b`). `ecx` holds 14 (in hex `0xe`). The processor calculates 91 + 14 = 105 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x5b` and is now `0x69`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
* rcx 0xf                15                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x69               105                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 14 (in hex `0xe`). `inc` adds 1, and now it holds 15 (in hex `0xf`).
- **Registers:**  `rcx` was `0xe` and is now `0xf`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x283              [ CF SF IF ]
  rcx 0xf                15                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x69               105                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 15 (in hex `0xf`), with the number 100 (in hex `0x64`). Secretly it subtracts: 15 − 100 = -85. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x283              [ CF SF IF ]
  rcx 0xf                15                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x69               105                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x216              [ PF AF IF ]
  rcx 0xf                15                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x78               120                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 105 (in hex `0x69`). `ecx` holds 15 (in hex `0xf`). The processor calculates 105 + 15 = 120 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x69` and is now `0x78`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x212              [ AF IF ]
* rcx 0x10               16                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x78               120                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 15 (in hex `0xf`). `inc` adds 1, and now it holds 16 (in hex `0x10`).
- **Registers:**  `rcx` was `0xf` and is now `0x10`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x10               16                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x78               120                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 16 (in hex `0x10`), with the number 100 (in hex `0x64`). Secretly it subtracts: 16 − 100 = -84. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x10               16                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x78               120                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
  rcx 0x10               16                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x88               136                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 120 (in hex `0x78`). `ecx` holds 16 (in hex `0x10`). The processor calculates 120 + 16 = 136 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x78` and is now `0x88`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
* rcx 0x11               17                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x88               136                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 16 (in hex `0x10`). `inc` adds 1, and now it holds 17 (in hex `0x11`).
- **Registers:**  `rcx` was `0x10` and is now `0x11`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x11               17                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x88               136                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 17 (in hex `0x11`), with the number 100 (in hex `0x64`). Secretly it subtracts: 17 − 100 = -83. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x293              [ CF AF SF IF ]
  rcx 0x11               17                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x88               136                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
  rcx 0x11               17                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x99               153                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 136 (in hex `0x88`). `ecx` holds 17 (in hex `0x11`). The processor calculates 136 + 17 = 153 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x88` and is now `0x99`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
* rcx 0x12               18                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x99               153                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 17 (in hex `0x11`). `inc` adds 1, and now it holds 18 (in hex `0x12`).
- **Registers:**  `rcx` was `0x11` and is now `0x12`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x12               18                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x99               153                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 18 (in hex `0x12`), with the number 100 (in hex `0x64`). Secretly it subtracts: 18 − 100 = -82. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x293              [ CF AF SF IF ]
  rcx 0x12               18                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x99               153                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
  rcx 0x12               18                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0xab               171                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 153 (in hex `0x99`). `ecx` holds 18 (in hex `0x12`). The processor calculates 153 + 18 = 171 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x99` and is now `0xab`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x202              [ IF ]
* rcx 0x13               19                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xab               171                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 18 (in hex `0x12`). `inc` adds 1, and now it holds 19 (in hex `0x13`).
- **Registers:**  `rcx` was `0x12` and is now `0x13`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x13               19                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xab               171                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 19 (in hex `0x13`), with the number 100 (in hex `0x64`). Secretly it subtracts: 19 − 100 = -81. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x13               19                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xab               171                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
  rcx 0x13               19                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0xbe               190                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 171 (in hex `0xab`). `ecx` holds 19 (in hex `0x13`). The processor calculates 171 + 19 = 190 and puts the result into `edx`.
- **Registers:**  `rdx` was `0xab` and is now `0xbe`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
* rcx 0x14               20                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xbe               190                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 19 (in hex `0x13`). `inc` adds 1, and now it holds 20 (in hex `0x14`).
- **Registers:**  `rcx` was `0x13` and is now `0x14`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x283              [ CF SF IF ]
  rcx 0x14               20                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xbe               190                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 20 (in hex `0x14`), with the number 100 (in hex `0x64`). Secretly it subtracts: 20 − 100 = -80. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x283              [ CF SF IF ]
  rcx 0x14               20                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xbe               190                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x216              [ PF AF IF ]
  rcx 0x14               20                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0xd2               210                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 190 (in hex `0xbe`). `ecx` holds 20 (in hex `0x14`). The processor calculates 190 + 20 = 210 and puts the result into `edx`.
- **Registers:**  `rdx` was `0xbe` and is now `0xd2`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
* rcx 0x15               21                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xd2               210                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 20 (in hex `0x14`). `inc` adds 1, and now it holds 21 (in hex `0x15`).
- **Registers:**  `rcx` was `0x14` and is now `0x15`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x15               21                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xd2               210                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 21 (in hex `0x15`), with the number 100 (in hex `0x64`). Secretly it subtracts: 21 − 100 = -79. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x287              [ CF PF SF IF ]
  rcx 0x15               21                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xd2               210                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
  rcx 0x15               21                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0xe7               231                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 210 (in hex `0xd2`). `ecx` holds 21 (in hex `0x15`). The processor calculates 210 + 21 = 231 and puts the result into `edx`.
- **Registers:**  `rdx` was `0xd2` and is now `0xe7`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
* rcx 0x16               22                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xe7               231                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 21 (in hex `0x15`). `inc` adds 1, and now it holds 22 (in hex `0x16`).
- **Registers:**  `rcx` was `0x15` and is now `0x16`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x16               22                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xe7               231                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 22 (in hex `0x16`), with the number 100 (in hex `0x64`). Secretly it subtracts: 22 − 100 = -78. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x287              [ CF PF SF IF ]
  rcx 0x16               22                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xe7               231                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
  rcx 0x16               22                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0xfd               253                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 231 (in hex `0xe7`). `ecx` holds 22 (in hex `0x16`). The processor calculates 231 + 22 = 253 and puts the result into `edx`.
- **Registers:**  `rdx` was `0xe7` and is now `0xfd`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
* rcx 0x17               23                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xfd               253                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 22 (in hex `0x16`). `inc` adds 1, and now it holds 23 (in hex `0x17`).
- **Registers:**  `rcx` was `0x16` and is now `0x17`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x283              [ CF SF IF ]
  rcx 0x17               23                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xfd               253                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 23 (in hex `0x17`), with the number 100 (in hex `0x64`). Secretly it subtracts: 23 − 100 = -77. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x283              [ CF SF IF ]
  rcx 0x17               23                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0xfd               253                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x216              [ PF AF IF ]
  rcx 0x17               23                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x114              276                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 253 (in hex `0xfd`). `ecx` holds 23 (in hex `0x17`). The processor calculates 253 + 23 = 276 and puts the result into `edx`.
- **Registers:**  `rdx` was `0xfd` and is now `0x114`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
* rcx 0x18               24                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x114              276                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 23 (in hex `0x17`). `inc` adds 1, and now it holds 24 (in hex `0x18`).
- **Registers:**  `rcx` was `0x17` and is now `0x18`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x18               24                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x114              276                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 24 (in hex `0x18`), with the number 100 (in hex `0x64`). Secretly it subtracts: 24 − 100 = -76. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x287              [ CF PF SF IF ]
  rcx 0x18               24                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x114              276                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
  rcx 0x18               24                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x12c              300                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 276 (in hex `0x114`). `ecx` holds 24 (in hex `0x18`). The processor calculates 276 + 24 = 300 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x114` and is now `0x12c`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x202              [ IF ]
* rcx 0x19               25                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 24 (in hex `0x18`). `inc` adds 1, and now it holds 25 (in hex `0x19`).
- **Registers:**  `rcx` was `0x18` and is now `0x19`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x283              [ CF SF IF ]
  rcx 0x19               25                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 25 (in hex `0x19`), with the number 100 (in hex `0x64`). Secretly it subtracts: 25 − 100 = -75. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x283              [ CF SF IF ]
  rcx 0x19               25                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x12c              300                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x212              [ AF IF ]
  rcx 0x19               25                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x145              325                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 300 (in hex `0x12c`). `ecx` holds 25 (in hex `0x19`). The processor calculates 300 + 25 = 325 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x12c` and is now `0x145`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
* rcx 0x1a               26                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x145              325                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 25 (in hex `0x19`). `inc` adds 1, and now it holds 26 (in hex `0x1a`).
- **Registers:**  `rcx` was `0x19` and is now `0x1a`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x283              [ CF SF IF ]
  rcx 0x1a               26                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x145              325                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 26 (in hex `0x1a`), with the number 100 (in hex `0x64`). Secretly it subtracts: 26 − 100 = -74. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x283              [ CF SF IF ]
  rcx 0x1a               26                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x145              325                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
  rcx 0x1a               26                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x15f              351                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 325 (in hex `0x145`). `ecx` holds 26 (in hex `0x1a`). The processor calculates 325 + 26 = 351 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x145` and is now `0x15f`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x206              [ PF IF ]
* rcx 0x1b               27                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x15f              351                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 26 (in hex `0x1a`). `inc` adds 1, and now it holds 27 (in hex `0x1b`).
- **Registers:**  `rcx` was `0x1a` and is now `0x1b`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x1b               27                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x15f              351                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 27 (in hex `0x1b`), with the number 100 (in hex `0x64`). Secretly it subtracts: 27 − 100 = -73. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x287              [ CF PF SF IF ]
  rcx 0x1b               27                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x15f              351                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x212              [ AF IF ]
  rcx 0x1b               27                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x17a              378                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 351 (in hex `0x15f`). `ecx` holds 27 (in hex `0x1b`). The processor calculates 351 + 27 = 378 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x15f` and is now `0x17a`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
* rcx 0x1c               28                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x17a              378                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 27 (in hex `0x1b`). `inc` adds 1, and now it holds 28 (in hex `0x1c`).
- **Registers:**  `rcx` was `0x1b` and is now `0x1c`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x1c               28                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x17a              378                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 28 (in hex `0x1c`), with the number 100 (in hex `0x64`). Secretly it subtracts: 28 − 100 = -72. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x287              [ CF PF SF IF ]
  rcx 0x1c               28                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x17a              378                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x216              [ PF AF IF ]
  rcx 0x1c               28                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x196              406                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 378 (in hex `0x17a`). `ecx` holds 28 (in hex `0x1c`). The processor calculates 378 + 28 = 406 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x17a` and is now `0x196`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
* rcx 0x1d               29                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x196              406                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 28 (in hex `0x1c`). `inc` adds 1, and now it holds 29 (in hex `0x1d`).
- **Registers:**  `rcx` was `0x1c` and is now `0x1d`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x283              [ CF SF IF ]
  rcx 0x1d               29                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x196              406                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 29 (in hex `0x1d`), with the number 100 (in hex `0x64`). Secretly it subtracts: 29 − 100 = -71. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x283              [ CF SF IF ]
  rcx 0x1d               29                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x196              406                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x212              [ AF IF ]
  rcx 0x1d               29                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x1b3              435                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 406 (in hex `0x196`). `ecx` holds 29 (in hex `0x1d`). The processor calculates 406 + 29 = 435 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x196` and is now `0x1b3`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
* rcx 0x1e               30                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1b3              435                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 29 (in hex `0x1d`). `inc` adds 1, and now it holds 30 (in hex `0x1e`).
- **Registers:**  `rcx` was `0x1d` and is now `0x1e`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x283              [ CF SF IF ]
  rcx 0x1e               30                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1b3              435                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 30 (in hex `0x1e`), with the number 100 (in hex `0x64`). Secretly it subtracts: 30 − 100 = -70. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x283              [ CF SF IF ]
  rcx 0x1e               30                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1b3              435                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x216              [ PF AF IF ]
  rcx 0x1e               30                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x1d1              465                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 435 (in hex `0x1b3`). `ecx` holds 30 (in hex `0x1e`). The processor calculates 435 + 30 = 465 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x1b3` and is now `0x1d1`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
* rcx 0x1f               31                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1d1              465                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 30 (in hex `0x1e`). `inc` adds 1, and now it holds 31 (in hex `0x1f`).
- **Registers:**  `rcx` was `0x1e` and is now `0x1f`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x1f               31                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1d1              465                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 31 (in hex `0x1f`), with the number 100 (in hex `0x64`). Secretly it subtracts: 31 − 100 = -69. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x287              [ CF PF SF IF ]
  rcx 0x1f               31                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1d1              465                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x216              [ PF AF IF ]
  rcx 0x1f               31                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x1f0              496                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 465 (in hex `0x1d1`). `ecx` holds 31 (in hex `0x1f`). The processor calculates 465 + 31 = 496 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x1d1` and is now `0x1f0`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x212              [ AF IF ]
* rcx 0x20               32                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1f0              496                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 31 (in hex `0x1f`). `inc` adds 1, and now it holds 32 (in hex `0x20`).
- **Registers:**  `rcx` was `0x1f` and is now `0x20`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x20               32                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1f0              496                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 32 (in hex `0x20`), with the number 100 (in hex `0x64`). Secretly it subtracts: 32 − 100 = -68. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x293              [ CF AF SF IF ]
  rcx 0x20               32                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x1f0              496                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
  rcx 0x20               32                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x210              528                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 496 (in hex `0x1f0`). `ecx` holds 32 (in hex `0x20`). The processor calculates 496 + 32 = 528 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x1f0` and is now `0x210`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
* rcx 0x21               33                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x210              528                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 32 (in hex `0x20`). `inc` adds 1, and now it holds 33 (in hex `0x21`).
- **Registers:**  `rcx` was `0x20` and is now `0x21`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x21               33                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x210              528                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 33 (in hex `0x21`), with the number 100 (in hex `0x64`). Secretly it subtracts: 33 − 100 = -67. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x21               33                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x210              528                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
  rcx 0x21               33                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x231              561                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 528 (in hex `0x210`). `ecx` holds 33 (in hex `0x21`). The processor calculates 528 + 33 = 561 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x210` and is now `0x231`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
* rcx 0x22               34                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x231              561                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 33 (in hex `0x21`). `inc` adds 1, and now it holds 34 (in hex `0x22`).
- **Registers:**  `rcx` was `0x21` and is now `0x22`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x22               34                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x231              561                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 34 (in hex `0x22`), with the number 100 (in hex `0x64`). Secretly it subtracts: 34 − 100 = -66. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x22               34                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x231              561                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 409, line 48: `add edx, ecx`

*add the counter to the sum*

```text
(gdb) x/i $rip
=> 0x7ff73842145e <main.main_Next>:    add    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421460     <main.main_Next+2>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x206              [ PF IF ]
  rcx 0x22               34                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
* rdx 0x253              595                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `edx` held 561 (in hex `0x231`). `ecx` holds 34 (in hex `0x22`). The processor calculates 561 + 34 = 595 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x231` and is now `0x253`. `rip` was `0x7ff73842145e` and is now `0x7ff738421460`. The instruction is 2 bytes long (`01 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 409, line 49: `inc ecx`

*count*

```text
(gdb) x/i $rip
=> 0x7ff738421460 <main.main_Next+2>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421462     <main.main_Next+4>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x202              [ IF ]
* rcx 0x23               35                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x253              595                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held 34 (in hex `0x22`). `inc` adds 1, and now it holds 35 (in hex `0x23`).
- **Registers:**  `rcx` was `0x22` and is now `0x23`. `rip` was `0x7ff738421460` and is now `0x7ff738421462`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 409, line 50: `cmp ecx, LAST`

*compare with the last number*

```text
(gdb) x/i $rip
=> 0x7ff738421462 <main.main_Next+4>:    cmp    ecx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff738421465     <main.main_Next+7>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x23               35                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x253              595                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds 35 (in hex `0x23`), with the number 100 (in hex `0x64`). Secretly it subtracts: 35 − 100 = -65. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff738421462` and is now `0x7ff738421465`. The instruction is 3 bytes long (`83 f9 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 409, line 51: `jle .main_Next`

*repeat until all are added*

```text
(gdb) x/i $rip
=> 0x7ff738421465 <main.main_Next+7>:    jle    0x7ff73842145e <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff738427170     140699777528176        r8  0x6a7190           6975888              * rip    0x7ff73842145e     <main.main_Next>
  rbx 0x7ff738427040     140699777527872        r9  0x6a3618           6960664                eflags 0x293              [ CF AF SF IF ]
  rcx 0x23               35                     r10 0xffb5648fcea2     281154541309602        cs     0x33               51
  rdx 0x253              595                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3c               60                     r13 0x69af90           6926224                es     0x2b               43
  rbp 0x7ff738427048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x69de40           6938176                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff738427040
0x5ffe80:    0x0000000000000001    0x00007ff7384210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/8xb 0x7ff738423000
0x7ff738423000 <__data_start__>:    0x73    0x75    0x6d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff738421465` and is now `0x7ff73842145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 139 of the 409 steps of `sum`.** You find all of them in the extra book [23-loops.pdf](../textbook/steps/23-loops.pdf).

---

## More Programs

The extra book [23-loops.pdf](../textbook/steps/23-loops.pdf) shows the steps of the other programs of this chapter, too: `broken` (39), `digits` (30), `down` (34), `endless` (7), `evens` (43), `fall` (74), `fixed` (43), `gaps` (27), `stairs` (114), `table` (87), `trace` (19).

[Back to Week 32](WEEK032.md)
