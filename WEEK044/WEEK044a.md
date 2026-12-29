# Week 44a: Every Line and Every Step in GDB

This is the second notebook of [Week 44](WEEK044.md), *Finding Mistakes Like a Professional: Seven Steps and Three Cases*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `treasure.asm`: the source code

```nasm
;
; FILE: treasure.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Coins:
  dd        10, 20, 30, 40, 50                                  ; five heaps of coins
Trap:
  dd        1000                                                ; something else, behind the coins

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should count 150 coins.
;
; @details It counts 1150.
;
; @param   None
; @retval  eax  should be 150
;
main:
.main_Start:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Coins]                                        ; load address of the first heap
  xor       eax, eax                                            ; nothing is counted yet
  xor       ecx, ecx                                            ; begin with the first heap
.main_Next:
  add       eax, [rbx+rcx*4]                                    ; add one heap
  inc       ecx                                                 ; go to the next heap
  cmp       ecx, 5                                              ; compare with the number of heaps
  jle       .main_Next                                          ; repeat for all heaps
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 12       | `default rel`           | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `global main`           | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `section .data`         | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 21       | `Coins:`                | A name for the memory that follows. In the code, `Coins` is the address of its first byte, and `[Coins]` is what lies there. |
| 22       | `dd 10, 20, 30, 40, 50` | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 23       | `Trap:`                 | A name for the memory that follows. In the code, `Trap` is the address of its first byte, and `[Trap]` is what lies there. |
| 24       | `dd 1000`               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 30       | `section .text`         | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `main:`                 | The function `main` begins here. What it does: Should count 150 coins. |
| 41       | `.main_Start:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 42       | `push rbx`              | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 43       | `lea rbx, [Coins]`      | It works out the address of `Coins` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 44       | `xor eax, eax`          | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 45       | `xor ecx, ecx`          | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 46       | `.main_Next:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 47       | `add eax, [rbx+rcx*4]`  | It adds the number in memory at the address in `rbx` plus `rcx` times 4 to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 48       | `inc ecx`               | It adds 1 to `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 49       | `cmp ecx, 5`            | It compares the number in `ecx` (4 bytes) with the number 5. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 50       | `jle .main_Next`        | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 51       | `pop rbx`               | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 52       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `treasure` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK044
PS> nasm -f win64 treasure.asm
PS> gcc treasure.obj -o treasure.exe
PS> gdb -q .\treasure.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff62e3a1450 in main ()
(gdb) x/i $rip
=> 0x7ff62e3a1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 44 treasure
```

#### Step 1 of 30, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff62e3a7170     140695314264432        r8  0x736d80           7564672              * rip    0x7ff62e3a1451     <main+1>
  rbx 0x7ff62e3a7040     140695314264128        r9  0x732e58           7548504                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff62e3a7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff62e3a1450` and is now `0x7ff62e3a1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 3a 2e f6 7f 00 00`. As a number that is `0x7ff62e3a7040`.

#### Step 2 of 30, line 43: `lea rbx, [Coins]`

*load address of the first heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1451 <main+1>:    lea    rbx,[rip+0x1ba8]        # 0x7ff62e3a3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff62e3a7170     140695314264432        r8  0x736d80           7564672              * rip    0x7ff62e3a1458     <main+8>
* rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff62e3a3000` goes into `rbx`. This is the address of `Coins`.
- **Registers:**  `rbx` was `0x7ff62e3a7040` and is now `0x7ff62e3a3000`. `rip` was `0x7ff62e3a1451` and is now `0x7ff62e3a1458`. The instruction is 7 bytes long (`48 8d 1d a8 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 30, line 44: `xor eax, eax`

*nothing is counted yet*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1458 <main+8>:    xor    eax,eax
(gdb) stepi
[New Thread 24736.0x37f4]
(gdb) info registers
* rax 0x0                0                      r8  0x736d80           7564672              * rip    0x7ff62e3a145a     <main+10>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 775582064 (in hex `0x2e3a7170`).
- **Registers:**  `rax` was `0x7ff62e3a7170` and is now `0x0`. `rip` was `0x7ff62e3a1458` and is now `0x7ff62e3a145a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 30, line 45: `xor ecx, ecx`

*begin with the first heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145a <main+10>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x736d80           7564672              * rip    0x7ff62e3a145c     <main.main_Next>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504                eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held `1`.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff62e3a145a` and is now `0x7ff62e3a145c`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 30, line 47: `add eax, [rbx+rcx*4]`

*add one heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145c <main.main_Next>:    add    eax,DWORD PTR [rbx+rcx*4]
(gdb) x/4xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0xa                10                     r8  0x736d80           7564672              * rip    0x7ff62e3a145f     <main.main_Next+3>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/4xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62e3a3000` and `rcx` holds `0`. It calculates `rbx+rcx*4` and gets `0x7ff62e3a3000`. That is the place that we call `Coins`. `eax` held `0`. The memory at `[rbx+rcx*4]` holds 10 (in hex `0xa`). The processor calculates 0 + 10 = 10 and puts the result into `eax`.
- **Registers:**  `rax` was `0x0` and is now `0xa`. `rip` was `0x7ff62e3a145c` and is now `0x7ff62e3a145f`. The instruction is 3 bytes long (`03 04 8b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62e3a3000` (`Coins`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 6 of 30, line 48: `inc ecx`

*go to the next heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145f <main.main_Next+3>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x736d80           7564672              * rip    0x7ff62e3a1461     <main.main_Next+5>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `ecx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x7ff62e3a145f` and is now `0x7ff62e3a1461`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 30, line 49: `cmp ecx, 5`

*compare with the number of heaps*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1461 <main.main_Next+5>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x736d80           7564672              * rip    0x7ff62e3a1464     <main.main_Next+8>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds `1`, with the number `5`. Secretly it subtracts: 1 − 5 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff62e3a1461` and is now `0x7ff62e3a1464`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 30, line 50: `jle .main_Next`

*repeat for all heaps*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1464 <main.main_Next+8>:    jle    0x7ff62e3a145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x736d80           7564672              * rip    0x7ff62e3a145c     <main.main_Next>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff62e3a1464` and is now `0x7ff62e3a145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 30, line 47: `add eax, [rbx+rcx*4]`

*add one heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145c <main.main_Next>:    add    eax,DWORD PTR [rbx+rcx*4]
(gdb) x/4xb 0x7ff62e3a3004
0x7ff62e3a3004 <__data_start__+4>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x1e               30                     r8  0x736d80           7564672              * rip    0x7ff62e3a145f     <main.main_Next+3>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/4xb 0x7ff62e3a3004
0x7ff62e3a3004 <__data_start__+4>:    0x14    0x00    0x00    0x00
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62e3a3000` and `rcx` holds `1`. It calculates `rbx+rcx*4` and gets `0x7ff62e3a3004`. That is the place that we call `Coins+4`. `eax` held 10 (in hex `0xa`). The memory at `[rbx+rcx*4]` holds 20 (in hex `0x14`). The processor calculates 10 + 20 = 30 and puts the result into `eax`.
- **Registers:**  `rax` was `0xa` and is now `0x1e`. `rip` was `0x7ff62e3a145c` and is now `0x7ff62e3a145f`. The instruction is 3 bytes long (`03 04 8b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62e3a3004` (`Coins+4`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 10 of 30, line 48: `inc ecx`

*go to the next heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145f <main.main_Next+3>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x736d80           7564672              * rip    0x7ff62e3a1461     <main.main_Next+5>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x202              [ IF ]
* rcx 0x2                2                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `ecx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rcx` was `0x1` and is now `0x2`. `rip` was `0x7ff62e3a145f` and is now `0x7ff62e3a1461`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 30, line 49: `cmp ecx, 5`

*compare with the number of heaps*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1461 <main.main_Next+5>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x736d80           7564672              * rip    0x7ff62e3a1464     <main.main_Next+8>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x2                2                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds `2`, with the number `5`. Secretly it subtracts: 2 − 5 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff62e3a1461` and is now `0x7ff62e3a1464`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 30, line 50: `jle .main_Next`

*repeat for all heaps*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1464 <main.main_Next+8>:    jle    0x7ff62e3a145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x736d80           7564672              * rip    0x7ff62e3a145c     <main.main_Next>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504                eflags 0x293              [ CF AF SF IF ]
  rcx 0x2                2                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff62e3a1464` and is now `0x7ff62e3a145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 30, line 47: `add eax, [rbx+rcx*4]`

*add one heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145c <main.main_Next>:    add    eax,DWORD PTR [rbx+rcx*4]
(gdb) x/4xb 0x7ff62e3a3008
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x3c               60                     r8  0x736d80           7564672              * rip    0x7ff62e3a145f     <main.main_Next+3>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x216              [ PF AF IF ]
  rcx 0x2                2                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/4xb 0x7ff62e3a3008
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62e3a3000` and `rcx` holds `2`. It calculates `rbx+rcx*4` and gets `0x7ff62e3a3008`. That is the place that we call `Coins+8`. `eax` held 30 (in hex `0x1e`). The memory at `[rbx+rcx*4]` holds 30 (in hex `0x1e`). The processor calculates 30 + 30 = 60 and puts the result into `eax`.
- **Registers:**  `rax` was `0x1e` and is now `0x3c`. `rip` was `0x7ff62e3a145c` and is now `0x7ff62e3a145f`. The instruction is 3 bytes long (`03 04 8b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62e3a3008` (`Coins+8`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 14 of 30, line 48: `inc ecx`

*go to the next heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145f <main.main_Next+3>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r8  0x736d80           7564672              * rip    0x7ff62e3a1461     <main.main_Next+5>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x206              [ PF IF ]
* rcx 0x3                3                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `ecx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rcx` was `0x2` and is now `0x3`. `rip` was `0x7ff62e3a145f` and is now `0x7ff62e3a1461`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 30, line 49: `cmp ecx, 5`

*compare with the number of heaps*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1461 <main.main_Next+5>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r8  0x736d80           7564672              * rip    0x7ff62e3a1464     <main.main_Next+8>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x3                3                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds `3`, with the number `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff62e3a1461` and is now `0x7ff62e3a1464`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 30, line 50: `jle .main_Next`

*repeat for all heaps*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1464 <main.main_Next+8>:    jle    0x7ff62e3a145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3c               60                     r8  0x736d80           7564672              * rip    0x7ff62e3a145c     <main.main_Next>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504                eflags 0x293              [ CF AF SF IF ]
  rcx 0x3                3                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff62e3a1464` and is now `0x7ff62e3a145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 30, line 47: `add eax, [rbx+rcx*4]`

*add one heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145c <main.main_Next>:    add    eax,DWORD PTR [rbx+rcx*4]
(gdb) x/4xb 0x7ff62e3a300c
0x7ff62e3a300c <__data_start__+12>:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r8  0x736d80           7564672              * rip    0x7ff62e3a145f     <main.main_Next+3>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x212              [ AF IF ]
  rcx 0x3                3                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/4xb 0x7ff62e3a300c
0x7ff62e3a300c <__data_start__+12>:    0x28    0x00    0x00    0x00
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62e3a3000` and `rcx` holds `3`. It calculates `rbx+rcx*4` and gets `0x7ff62e3a300c`. That is the place that we call `Coins+12`. `eax` held 60 (in hex `0x3c`). The memory at `[rbx+rcx*4]` holds 40 (in hex `0x28`). The processor calculates 60 + 40 = 100 and puts the result into `eax`.
- **Registers:**  `rax` was `0x3c` and is now `0x64`. `rip` was `0x7ff62e3a145c` and is now `0x7ff62e3a145f`. The instruction is 3 bytes long (`03 04 8b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62e3a300c` (`Coins+12`): `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 18 of 30, line 48: `inc ecx`

*go to the next heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145f <main.main_Next+3>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x736d80           7564672              * rip    0x7ff62e3a1461     <main.main_Next+5>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x202              [ IF ]
* rcx 0x4                4                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `ecx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rcx` was `0x3` and is now `0x4`. `rip` was `0x7ff62e3a145f` and is now `0x7ff62e3a1461`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 30, line 49: `cmp ecx, 5`

*compare with the number of heaps*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1461 <main.main_Next+5>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x736d80           7564672              * rip    0x7ff62e3a1464     <main.main_Next+8>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x4                4                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds `4`, with the number `5`. Secretly it subtracts: 4 − 5 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff62e3a1461` and is now `0x7ff62e3a1464`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 30, line 50: `jle .main_Next`

*repeat for all heaps*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1464 <main.main_Next+8>:    jle    0x7ff62e3a145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x736d80           7564672              * rip    0x7ff62e3a145c     <main.main_Next>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x4                4                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff62e3a1464` and is now `0x7ff62e3a145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 30, line 47: `add eax, [rbx+rcx*4]`

*add one heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145c <main.main_Next>:    add    eax,DWORD PTR [rbx+rcx*4]
(gdb) x/4xb 0x7ff62e3a3010
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x96               150                    r8  0x736d80           7564672              * rip    0x7ff62e3a145f     <main.main_Next+3>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x206              [ PF IF ]
  rcx 0x4                4                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/4xb 0x7ff62e3a3010
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62e3a3000` and `rcx` holds `4`. It calculates `rbx+rcx*4` and gets `0x7ff62e3a3010`. That is the place that we call `Coins+16`. `eax` held 100 (in hex `0x64`). The memory at `[rbx+rcx*4]` holds 50 (in hex `0x32`). The processor calculates 100 + 50 = 150 and puts the result into `eax`.
- **Registers:**  `rax` was `0x64` and is now `0x96`. `rip` was `0x7ff62e3a145c` and is now `0x7ff62e3a145f`. The instruction is 3 bytes long (`03 04 8b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62e3a3010` (`Coins+16`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 22 of 30, line 48: `inc ecx`

*go to the next heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145f <main.main_Next+3>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x96               150                    r8  0x736d80           7564672              * rip    0x7ff62e3a1461     <main.main_Next+5>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504                eflags 0x206              [ PF IF ]
* rcx 0x5                5                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `ecx` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `rcx` was `0x4` and is now `0x5`. `rip` was `0x7ff62e3a145f` and is now `0x7ff62e3a1461`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 30, line 49: `cmp ecx, 5`

*compare with the number of heaps*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1461 <main.main_Next+5>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x96               150                    r8  0x736d80           7564672              * rip    0x7ff62e3a1464     <main.main_Next+8>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x246              [ PF ZF IF ]
  rcx 0x5                5                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds `5`, with the number `5`. Secretly it subtracts: 5 − 5 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff62e3a1461` and is now `0x7ff62e3a1464`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 30, line 50: `jle .main_Next`

*repeat for all heaps*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1464 <main.main_Next+8>:    jle    0x7ff62e3a145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x96               150                    r8  0x736d80           7564672              * rip    0x7ff62e3a145c     <main.main_Next>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504                eflags 0x246              [ PF ZF IF ]
  rcx 0x5                5                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff62e3a1464` and is now `0x7ff62e3a145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 30, line 47: `add eax, [rbx+rcx*4]`

*add one heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145c <main.main_Next>:    add    eax,DWORD PTR [rbx+rcx*4]
(gdb) x/4xb 0x7ff62e3a3014
0x7ff62e3a3014 <Trap>:    0xe8    0x03    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x47e              1150                   r8  0x736d80           7564672              * rip    0x7ff62e3a145f     <main.main_Next+3>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x206              [ PF IF ]
  rcx 0x5                5                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/4xb 0x7ff62e3a3014
0x7ff62e3a3014 <Trap>:    0xe8    0x03    0x00    0x00
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff62e3a3000` and `rcx` holds `5`. It calculates `rbx+rcx*4` and gets `0x7ff62e3a3014`. That is the place that we call `Trap`. `eax` held 150 (in hex `0x96`). The memory at `[rbx+rcx*4]` holds 1000 (in hex `0x3e8`). The processor calculates 150 + 1000 = 1150 and puts the result into `eax`.
- **Registers:**  `rax` was `0x96` and is now `0x47e`. `rip` was `0x7ff62e3a145c` and is now `0x7ff62e3a145f`. The instruction is 3 bytes long (`03 04 8b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff62e3a3014` (`Trap`): `e8 03 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 1000 (in hex `0x3e8`).

#### Step 26 of 30, line 48: `inc ecx`

*go to the next heap*

```text
(gdb) x/i $rip
=> 0x7ff62e3a145f <main.main_Next+3>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x47e              1150                   r8  0x736d80           7564672              * rip    0x7ff62e3a1461     <main.main_Next+5>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504                eflags 0x206              [ PF IF ]
* rcx 0x6                6                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `ecx` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `rcx` was `0x5` and is now `0x6`. `rip` was `0x7ff62e3a145f` and is now `0x7ff62e3a1461`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 30, line 49: `cmp ecx, 5`

*compare with the number of heaps*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1461 <main.main_Next+5>:    cmp    ecx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x47e              1150                   r8  0x736d80           7564672              * rip    0x7ff62e3a1464     <main.main_Next+8>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504              * eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** `cmp` compares `ecx`, which holds `6`, with the number `5`. Secretly it subtracts: 6 − 5 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff62e3a1461` and is now `0x7ff62e3a1464`. The instruction is 3 bytes long (`83 f9 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 30, line 50: `jle .main_Next`

*repeat for all heaps*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1464 <main.main_Next+8>:    jle    0x7ff62e3a145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x47e              1150                   r8  0x736d80           7564672              * rip    0x7ff62e3a1466     <main.main_Next+10>
  rbx 0x7ff62e3a3000     140695314247680        r9  0x732e58           7548504                eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe80           0x5ffe80               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff62e3a7040    0x00007ff62e3a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff62e3a1464` and is now `0x7ff62e3a1466`. The instruction is 2 bytes long (`7e f6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 30, line 51: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1466 <main.main_Next+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x47e              1150                   r8  0x736d80           7564672              * rip    0x7ff62e3a1467     <main.main_Next+11>
* rbx 0x7ff62e3a7040     140695314264128        r9  0x732e58           7548504                eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff62e3a10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff62e3a1470    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff62e3a7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x7ff62e3a3000` and is now `0x7ff62e3a7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff62e3a1466` and is now `0x7ff62e3a1467`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 3a 2e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 30 of 30, line 52: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff62e3a1467 <main.main_Next+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x47e              1150                   r8  0x736d80           7564672              * rip    0x7ff62e3a10c9     <__tmainCRTStartup+…
  rbx 0x7ff62e3a7040     140695314264128        r9  0x732e58           7548504                eflags 0x202              [ IF ]
  rcx 0x6                6                      r10 0x964edf89cf3e     165265501966142        cs     0x33               51
  rdx 0x72df10           7528208                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x72df10           7528208                es     0x2b               43
  rbp 0x7ff62e3a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x72de80           7528064                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff62e3a1470
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/24xb 0x7ff62e3a3000
0x7ff62e3a3000 <__data_start__>:    0x0a    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x7ff62e3a3008 <__data_start__+8>:    0x1e    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x7ff62e3a3010 <__data_start__+16>:    0x32    0x00    0x00    0x00    0xe8    0x03    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff62e3a10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff62e3a1467` and is now `0x7ff62e3a10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 3a 2e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `beeps.asm`: the source code

```nasm
;
; FILE: beeps.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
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
; @brief   Pretends to make a sound.
;
; @details It uses r10 for its own work.
;
; @param   None
; @retval  None
;
Beep:
.Beep_Work:
  mov       r10d, 5                                             ; prepare the sound
.Beep_Next:
  dec       r10d                                                ; play a piece of it
  jnz       .Beep_Next                                          ; repeat until it is over
  ret                                                           ; return to caller

;
; @brief   Should beep three times and give 3.
;
; @details It never ends.
;
; @param   None
; @retval  eax  should be 3
;
main:
.main_Start:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r10d, 0                                             ; no beep yet
.main_Next:
  call      Beep                                                ; make a sound
  inc       r10d                                                ; count it
  cmp       r10d, 3                                             ; compare with the count
  jl        .main_Next                                          ; repeat until all are done
  mov       eax, r10d                                           ; load the count
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**         | **What it does**                                             |
| -------- | ---------------- | ------------------------------------------------------------ |
| 12       | `global main`    | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`  | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `Beep:`          | The function `Beep` begins here. What it does: Pretends to make a sound. |
| 29       | `.Beep_Work:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Beep_Work`. |
| 30       | `mov r10d, 5`    | It puts the number 5 into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 31       | `.Beep_Next:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Beep_Next`. |
| 32       | `dec r10d`       | It subtracts 1 from `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 33       | `jnz .Beep_Next` | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Beep_Next`. If no, it simply goes on with the next line. |
| 34       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 44       | `main:`          | The function `main` begins here. What it does: Should beep three times and give 3. |
| 45       | `.main_Start:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 46       | `sub rsp, 40`    | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `mov r10d, 0`    | It puts the number 0 into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 48       | `.main_Next:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 49       | `call Beep`      | It calls the function `Beep`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Beep`. When `Beep` is done, its `ret` comes back to the next line. What `Beep` does: Pretends to make a sound. |
| 50       | `inc r10d`       | It adds 1 to `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 51       | `cmp r10d, 3`    | It compares the number in `r10d` (4 bytes) with the number 3. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 52       | `jl .main_Next`  | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 53       | `mov eax, r10d`  | It copies the number in `r10d` into `eax`. `r10d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 54       | `add rsp, 40`    | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 55       | `ret`            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `beeps` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK044
PS> nasm -f win64 beeps.asm
PS> gcc beeps.obj -o beeps.exe
PS> gdb -q .\beeps.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6b95a145c in main ()
(gdb) x/i $rip
=> 0x7ff6b95a145c <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 44 beeps
```

#### Step 1 of 34, line 46: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b95a145c <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1460     <main+4>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x55fe83e82762     94551623083874         cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b95a7040
0x5ffe80:    0x0000000000000001    0x00007ff6b95a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff6b95a145c` and is now `0x7ff6b95a1460`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 34, line 47: `mov r10d, 0`

*no beep yet*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1460 <main+4>:    mov    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1466     <main.main_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                    * r10 0x0                0                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b95a7040
0x5ffe80:    0x0000000000000001    0x00007ff6b95a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It puts the number `0` into `r10d`. That fills 4 bytes. Before, `r10d` held `0x83e82762`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x55fe83e82762` and is now `0x0`. `rip` was `0x7ff6b95a1460` and is now `0x7ff6b95a1466`. The instruction is 6 bytes long (`41 ba 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 34, line 49: `call Beep`

*make a sound*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1466 <main.main_Next>:    call   0x7ff6b95a1450 <Beep.Beep_Work>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1450     <Beep.Beep_Work>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b95a146b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Beep`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6b95a1466` and is now `0x7ff6b95a1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `6b 14 5a b9 f6 7f 00 00`. As a number that is `0x7ff6b95a146b`.

#### Step 4 of 34, line 30: `mov r10d, 5`

*prepare the sound*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1450 <Beep.Beep_Work>:    mov    r10d,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1456     <Beep.Beep_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                    * r10 0x5                5                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It puts the number `5` into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x5`. `rip` was `0x7ff6b95a1450` and is now `0x7ff6b95a1456`. The instruction is 6 bytes long (`41 ba 05 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1456 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1459     <Beep.Beep_Next+3>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112              * eflags 0x202              [ IF ]
  rcx 0x1                1                    * r10 0x4                4                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** `r10d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r10` was `0x5` and is now `0x4`. `rip` was `0x7ff6b95a1456` and is now `0x7ff6b95a1459`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1459 <Beep.Beep_Next+3>:    jne    0x7ff6b95a1456 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1456     <Beep.Beep_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x4                4                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b95a1459` and is now `0x7ff6b95a1456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1456 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1459     <Beep.Beep_Next+3>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                    * r10 0x3                3                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** `r10d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r10` was `0x4` and is now `0x3`. `rip` was `0x7ff6b95a1456` and is now `0x7ff6b95a1459`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1459 <Beep.Beep_Next+3>:    jne    0x7ff6b95a1456 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1456     <Beep.Beep_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3                3                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b95a1459` and is now `0x7ff6b95a1456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1456 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1459     <Beep.Beep_Next+3>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112              * eflags 0x202              [ IF ]
  rcx 0x1                1                    * r10 0x2                2                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** `r10d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r10` was `0x3` and is now `0x2`. `rip` was `0x7ff6b95a1456` and is now `0x7ff6b95a1459`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1459 <Beep.Beep_Next+3>:    jne    0x7ff6b95a1456 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1456     <Beep.Beep_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x2                2                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b95a1459` and is now `0x7ff6b95a1456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1456 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1459     <Beep.Beep_Next+3>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x202              [ IF ]
  rcx 0x1                1                    * r10 0x1                1                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** `r10d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r10` was `0x2` and is now `0x1`. `rip` was `0x7ff6b95a1456` and is now `0x7ff6b95a1459`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1459 <Beep.Beep_Next+3>:    jne    0x7ff6b95a1456 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1456     <Beep.Beep_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1                1                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b95a1459` and is now `0x7ff6b95a1456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1456 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1459     <Beep.Beep_Next+3>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                    * r10 0x0                0                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** `r10d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r10` was `0x1` and is now `0x0`. `rip` was `0x7ff6b95a1456` and is now `0x7ff6b95a1459`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1459 <Beep.Beep_Next+3>:    jne    0x7ff6b95a1456 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a145b     <Beep.Beep_Next+5>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6b95a1459` and is now `0x7ff6b95a145b`. The instruction is 2 bytes long (`75 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 34, line 34: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b95a145b <Beep.Beep_Next+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a146b     <main.main_Next+5>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b95a7040
0x5ffe80:    0x0000000000000001    0x00007ff6b95a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b95a146b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6b95a145b` and is now `0x7ff6b95a146b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `6b 14 5a b9 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 34, line 50: `inc r10d`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff6b95a146b <main.main_Next+5>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a146e     <main.main_Next+8>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112              * eflags 0x202              [ IF ]
  rcx 0x1                1                    * r10 0x1                1                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b95a7040
0x5ffe80:    0x0000000000000001    0x00007ff6b95a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `r10d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r10` was `0x0` and is now `0x1`. `rip` was `0x7ff6b95a146b` and is now `0x7ff6b95a146e`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 34, line 51: `cmp r10d, 3`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6b95a146e <main.main_Next+8>:    cmp    r10d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1472     <main.main_Next+12>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x1                1                      r10 0x1                1                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b95a7040
0x5ffe80:    0x0000000000000001    0x00007ff6b95a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `r10d`, which holds `1`, with the number `3`. Secretly it subtracts: 1 − 3 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b95a146e` and is now `0x7ff6b95a1472`. The instruction is 4 bytes long (`41 83 fa 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 34, line 52: `jl .main_Next`

*repeat until all are done*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1472 <main.main_Next+12>:    jl     0x7ff6b95a1466 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1466     <main.main_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x293              [ CF AF SF IF ]
  rcx 0x1                1                      r10 0x1                1                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b95a7040
0x5ffe80:    0x0000000000000001    0x00007ff6b95a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b95a1472` and is now `0x7ff6b95a1466`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 34, line 49: `call Beep`

*make a sound*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1466 <main.main_Next>:    call   0x7ff6b95a1450 <Beep.Beep_Work>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1450     <Beep.Beep_Work>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x293              [ CF AF SF IF ]
  rcx 0x1                1                      r10 0x1                1                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b95a146b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Beep`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6b95a1466` and is now `0x7ff6b95a1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `6b 14 5a b9 f6 7f 00 00`. As a number that is `0x7ff6b95a146b`.

#### Step 20 of 34, line 30: `mov r10d, 5`

*prepare the sound*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1450 <Beep.Beep_Work>:    mov    r10d,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1456     <Beep.Beep_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x293              [ CF AF SF IF ]
  rcx 0x1                1                    * r10 0x5                5                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It puts the number `5` into `r10d`. That fills 4 bytes. Before, `r10d` held `1`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x1` and is now `0x5`. `rip` was `0x7ff6b95a1450` and is now `0x7ff6b95a1456`. The instruction is 6 bytes long (`41 ba 05 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1456 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1459     <Beep.Beep_Next+3>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112              * eflags 0x203              [ CF IF ]
  rcx 0x1                1                    * r10 0x4                4                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** `r10d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r10` was `0x5` and is now `0x4`. `rip` was `0x7ff6b95a1456` and is now `0x7ff6b95a1459`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `dec` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1459 <Beep.Beep_Next+3>:    jne    0x7ff6b95a1456 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1456     <Beep.Beep_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x203              [ CF IF ]
  rcx 0x1                1                      r10 0x4                4                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b95a1459` and is now `0x7ff6b95a1456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1456 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1459     <Beep.Beep_Next+3>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112              * eflags 0x207              [ CF PF IF ]
  rcx 0x1                1                    * r10 0x3                3                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** `r10d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r10` was `0x4` and is now `0x3`. `rip` was `0x7ff6b95a1456` and is now `0x7ff6b95a1459`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 1. `dec` never touches it. Now: `CF=1` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1459 <Beep.Beep_Next+3>:    jne    0x7ff6b95a1456 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1456     <Beep.Beep_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x207              [ CF PF IF ]
  rcx 0x1                1                      r10 0x3                3                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b95a1459` and is now `0x7ff6b95a1456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1456 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1459     <Beep.Beep_Next+3>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112              * eflags 0x203              [ CF IF ]
  rcx 0x1                1                    * r10 0x2                2                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** `r10d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r10` was `0x3` and is now `0x2`. `rip` was `0x7ff6b95a1456` and is now `0x7ff6b95a1459`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `dec` never touches it. Now: `CF=1` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1459 <Beep.Beep_Next+3>:    jne    0x7ff6b95a1456 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1456     <Beep.Beep_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x203              [ CF IF ]
  rcx 0x1                1                      r10 0x2                2                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b95a1459` and is now `0x7ff6b95a1456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1456 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1459     <Beep.Beep_Next+3>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x203              [ CF IF ]
  rcx 0x1                1                    * r10 0x1                1                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** `r10d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r10` was `0x2` and is now `0x1`. `rip` was `0x7ff6b95a1456` and is now `0x7ff6b95a1459`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `dec` never touches it. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1459 <Beep.Beep_Next+3>:    jne    0x7ff6b95a1456 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1456     <Beep.Beep_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x203              [ CF IF ]
  rcx 0x1                1                      r10 0x1                1                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Beep_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b95a1459` and is now `0x7ff6b95a1456`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 34, line 32: `dec r10d`

*play a piece of it*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1456 <Beep.Beep_Next>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1459     <Beep.Beep_Next+3>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112              * eflags 0x247              [ CF PF ZF IF ]
  rcx 0x1                1                    * r10 0x0                0                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** `r10d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r10` was `0x1` and is now `0x0`. `rip` was `0x7ff6b95a1456` and is now `0x7ff6b95a1459`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 1. `dec` never touches it. Now: `CF=1` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 34, line 33: `jnz .Beep_Next`

*repeat until it is over*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1459 <Beep.Beep_Next+3>:    jne    0x7ff6b95a1456 <Beep.Beep_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a145b     <Beep.Beep_Next+5>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x247              [ CF PF ZF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6b95a146b    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6b95a7040    0x0000000000000001
0x5ffe88:    0x00007ff6b95a10c9    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6b95a1459` and is now `0x7ff6b95a145b`. The instruction is 2 bytes long (`75 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 34, line 34: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b95a145b <Beep.Beep_Next+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a146b     <main.main_Next+5>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x247              [ CF PF ZF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b95a7040
0x5ffe80:    0x0000000000000001    0x00007ff6b95a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b95a146b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6b95a145b` and is now `0x7ff6b95a146b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `6b 14 5a b9 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 32 of 34, line 50: `inc r10d`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff6b95a146b <main.main_Next+5>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a146e     <main.main_Next+8>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112              * eflags 0x203              [ CF IF ]
  rcx 0x1                1                    * r10 0x1                1                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b95a7040
0x5ffe80:    0x0000000000000001    0x00007ff6b95a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `r10d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r10` was `0x0` and is now `0x1`. `rip` was `0x7ff6b95a146b` and is now `0x7ff6b95a146e`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `inc` never touches it. Now: `CF=1` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 34, line 51: `cmp r10d, 3`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6b95a146e <main.main_Next+8>:    cmp    r10d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1472     <main.main_Next+12>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x1                1                      r10 0x1                1                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b95a7040
0x5ffe80:    0x0000000000000001    0x00007ff6b95a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `r10d`, which holds `1`, with the number `3`. Secretly it subtracts: 1 − 3 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b95a146e` and is now `0x7ff6b95a1472`. The instruction is 4 bytes long (`41 83 fa 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 34, line 52: `jl .main_Next`

*repeat until all are done*

```text
(gdb) x/i $rip
=> 0x7ff6b95a1472 <main.main_Next+12>:    jl     0x7ff6b95a1466 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6b95a7170     140697648394608        r8  0x75baf0           7715568              * rip    0x7ff6b95a1466     <main.main_Next>
  rbx 0x7ff6b95a7040     140697648394304        r9  0x75b928           7715112                eflags 0x293              [ CF AF SF IF ]
  rcx 0x1                1                      r10 0x1                1                      cs     0x33               51
  rdx 0x758750           7702352                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x758750           7702352                es     0x2b               43
  rbp 0x7ff6b95a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7586e0           7702240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6b95a7040
0x5ffe80:    0x0000000000000001    0x00007ff6b95a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b95a1472` and is now `0x7ff6b95a1466`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

This program goes on. But from here on it only repeats lines that you have already seen, with other numbers. So we stop here.

**3 lines did not run.** This program never comes there, because it repeats the same lines forever. You find the words for each line above:

`53` `mov eax, r10d`<br>`54` `add rsp, 40`<br>`55` `ret`

---

## `pointer.asm`: the source code

```nasm
;
; FILE: pointer.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Lives:
  dd        5                                                   ; lives of the player
Where:
  dq        Lives                                               ; address of the lives

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Should load the lives over their address.
;
; @details It crashes.
;
; @param   None
; @retval  eax  should be 5
;
main:
.main_Start:
  mov       ecx, [Where]                                        ; load the address of the lives
  mov       eax, [rcx]                                          ; load the lives
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**           | **What it does**                                             |
| -------- | ------------------ | ------------------------------------------------------------ |
| 12       | `default rel`      | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `global main`      | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `section .data`    | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 21       | `Lives:`           | A name for the memory that follows. In the code, `Lives` is the address of its first byte, and `[Lives]` is what lies there. |
| 22       | `dd 5`             | It writes a number into memory. `dd` means 4 bytes for each number. |
| 23       | `Where:`           | A name for the memory that follows. In the code, `Where` is the address of its first byte, and `[Where]` is what lies there. |
| 24       | `dq Lives`         | It writes a number into memory. `dq` means 8 bytes for each number. |
| 30       | `section .text`    | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `main:`            | The function `main` begins here. What it does: Should load the lives over their address. |
| 41       | `.main_Start:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 42       | `mov ecx, [Where]` | It goes to the memory at the place that is called `Where`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 43       | `mov eax, [rcx]`   | It goes to the memory at the address in `rcx`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 44       | `ret`              | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `pointer` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK044
PS> nasm -f win64 pointer.asm
PS> gcc pointer.obj -o pointer.exe
PS> gdb -q .\pointer.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff681dc1450 in main ()
(gdb) x/i $rip
=> 0x7ff681dc1450 <main>:    mov    ecx,DWORD PTR [rip+0x1bae]        # 0x7ff681dc3004 <Where>
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 44 pointer
```

#### Step 1 of 2, line 42: `mov ecx, [Where]`

*load the address of the lives*

```text
(gdb) x/i $rip
=> 0x7ff681dc1450 <main>:    mov    ecx,DWORD PTR [rip+0x1bae]        # 0x7ff681dc3004 <Where>
(gdb) x/4xb 0x7ff681dc3004
0x7ff681dc3004 <Where>:    0x00    0x30    0xdc    0x81
(gdb) stepi
(gdb) info registers
  rax 0x7ff681dc7170     140696717390192        r8  0x70ba40           7387712              * rip    0x7ff681dc1456     <main+6>
  rbx 0x7ff681dc7040     140696717389888        r9  0x70b7f8           7387128                eflags 0x206              [ PF IF ]
* rcx 0x81dc3000         2178691072             r10 0xc36034fe6a8a     214817973365386        cs     0x33               51
  rdx 0x708700           7374592                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x708700           7374592                es     0x2b               43
  rbp 0x7ff681dc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x708690           7374480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff681dc10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff681dc1460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x7ff681dc3004
0x7ff681dc3004 <Where>:    0x00    0x30    0xdc    0x81
(gdb) x/12xb 0x7ff681dc3000
0x7ff681dc3000 <__data_start__>:    0x05    0x00    0x00    0x00    0x00    0x30    0xdc    0x81
0x7ff681dc3008 <Where+4>:    0xf6    0x7f    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff681dc3004`. That is the place that we call `Where`. It copies 4 bytes from the memory at `[Where]` into `ecx`. The number is `0x81dc3000`. Before, `ecx` held `1`. That old number is gone now. The memory at `[Where]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x81dc3000`. `rip` was `0x7ff681dc1450` and is now `0x7ff681dc1456`. The instruction is 6 bytes long (`8b 0d ae 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff681dc3004` (`Where`): `00 30 dc 81`. The lowest byte stands first. Reading does not change them. As a number that is `0x81dc3000`.

#### Step 2 of 2, line 43: `mov eax, [rcx]`

*load the lives*

```text
(gdb) x/i $rip
=> 0x7ff681dc1456 <main+6>:    mov    eax,DWORD PTR [rcx]
(gdb) x/4xb 0x81dc3000
Cannot access memory at address 0x81dc3000
(gdb) stepi
(gdb) info program
Last stopped for thread 1 (Thread 5328.0x5548).
    Using the running image of child process 5328.
Program stopped at 0x7ff681dc1456.
It stopped with signal SIGSEGV, Segmentation fault.
(gdb) info registers
  rax 0x7ff681dc7170     140696717390192        r8  0x70ba40           7387712                rip    0x7ff681dc1456     <main+6>
  rbx 0x7ff681dc7040     140696717389888        r9  0x70b7f8           7387128              * eflags 0x10306            [ PF TF IF RF ]
  rcx 0x81dc3000         2178691072             r10 0xc36034fe6a8a     214817973365386        cs     0x33               51
  rdx 0x708700           7374592                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x30               48                     r13 0x708700           7374592                es     0x2b               43
  rbp 0x7ff681dc7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x708690           7374480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff681dc10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff681dc1460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/4xb 0x81dc3000
Cannot access memory at address 0x81dc3000
(gdb) x/12xb 0x7ff681dc3000
0x7ff681dc3000 <__data_start__>:    0x05    0x00    0x00    0x00    0x00    0x30    0xdc    0x81
0x7ff681dc3008 <Where+4>:    0xf6    0x7f    0x00    0x00
```

- **What:** The instruction wants the memory at `0x81dc3000`. **The program crashes here.** The processor cannot do this step. The program has touched memory in a way that is not allowed. Windows calls that an access violation, `0xc0000005`. `gdb` calls it `SIGSEGV`. The registers keep their numbers, and `rip` still points to this instruction. Compare this step with the text of the lesson: the mistake is on purpose.
- **Registers:**  `rip` is still `0x7ff681dc1456`. It still points to the same instruction. All other registers keep their numbers.
- **Flags:** No flag changes, because the step was not done. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step was not done. No byte in memory has changed.

This was the last step.

**One line did not run.** The program crashes before it comes there. You find the words for each line above:

`44` `ret`

---

## `tests.asm`: the source code

```nasm
;
; FILE: tests.asm
;
; DESCRIPTION:
; Tests the function Clamp with a list of examples.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 5                             ; number of examples
SIZE                          equ 16                            ; bytes of one example

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Examples:
  dd        50, 0, 100, 50                                      ; a number in between
  dd        -1, 0, 100, 0                                       ; one below the lower limit
  dd        0, 0, 100, 0                                        ; exactly the lower limit
  dd        100, 0, 100, 100                                    ; exactly the upper limit
  dd        101, 0, 100, 100                                    ; one above the upper limit
Text_Bad:
  db        "Clamp(%d) gives %d", 10, 0                         ; line for a mistake
Text_Done:
  db        "%d tests, %d mistakes", 10, 0                      ; last line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Keeps a number between two limits.
;
; @details It changes only eax.
;
; @param   ecx  the number
; @param   edx  the lower limit
; @param   r8d  the upper limit
; @retval  eax  the number inside the limits
;
Clamp:
.Clamp_Start:
  mov       eax, ecx                                            ; begin with the number
.Clamp_Lower:
  cmp       eax, edx                                            ; compare with the lower limit
  jge       .Clamp_Upper                                        ; branch if it is not too small
  mov       eax, edx                                            ; take the lower limit
.Clamp_Upper:
  cmp       eax, r8d                                            ; compare with the upper limit
  jle       .Clamp_Done                                         ; branch if it is not too large
  mov       eax, r8d                                            ; take the upper limit
.Clamp_Done:
  ret                                                           ; return to caller

;
; @brief   Compares every result with the one that we expect.
;
; @details An example has four numbers: input, two limits and the right answer.
;
; @param   None
; @retval  eax  how many mistakes
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Examples]                                     ; load address of the first example
  mov       r12d, COUNT                                         ; load the number of examples
  mov       r13d, 0                                             ; no mistake yet
.main_Next:
  mov       ecx, [rbx]                                          ; load the input
  mov       edx, [rbx+4]                                        ; load the lower limit
  mov       r8d, [rbx+8]                                        ; load the upper limit
  call      Clamp                                               ; try it
  cmp       eax, [rbx+12]                                       ; compare with the right answer
  je        .main_Good                                          ; branch if they are equal
  inc       r13d                                                ; count the mistake
  lea       rcx, [Text_Bad]                                     ; load address of the line
  mov       edx, [rbx]                                          ; load the input
  mov       r8d, eax                                            ; load the wrong answer
  call      printf                                              ; show it
.main_Good:
  add       rbx, SIZE                                           ; go to the next example
  dec       r12d                                                ; one example less
  jnz       .main_Next                                          ; repeat for all examples
  lea       rcx, [Text_Done]                                    ; load address of the line
  mov       edx, COUNT                                          ; load the number of tests
  mov       r8d, r13d                                           ; load the mistakes
  call      printf                                              ; show it
.main_Pop_Registers:
  mov       eax, r13d                                           ; load the mistakes
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                            | **What it does**                                             |
| -------- | ----------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                       | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                     | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `COUNT equ 5`                       | It gives a number a name: `COUNT` means `5` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `SIZE equ 16`                       | It gives a number a name: `SIZE` means `16` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`                     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Examples:`                         | A name for the memory that follows. In the code, `Examples` is the address of its first byte, and `[Examples]` is what lies there. |
| 27       | `dd 50, 0, 100, 50`                 | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 28       | `dd -1, 0, 100, 0`                  | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 29       | `dd 0, 0, 100, 0`                   | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 30       | `dd 100, 0, 100, 100`               | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 31       | `dd 101, 0, 100, 100`               | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 32       | `Text_Bad:`                         | A name for the memory that follows. In the code, `Text_Bad` is the address of its first byte, and `[Text_Bad]` is what lies there. |
| 33       | `db "Clamp(%d) gives %d", 10, 0`    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `Text_Done:`                        | A name for the memory that follows. In the code, `Text_Done` is the address of its first byte, and `[Text_Done]` is what lies there. |
| 35       | `db "%d tests, %d mistakes", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 41       | `section .text`                     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 53       | `Clamp:`                            | The function `Clamp` begins here. What it does: Keeps a number between two limits. |
| 54       | `.Clamp_Start:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Clamp_Start`. |
| 55       | `mov eax, ecx`                      | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 56       | `.Clamp_Lower:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Clamp_Lower`. |
| 57       | `cmp eax, edx`                      | It compares the number in `eax` (4 bytes) with the number in `edx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 58       | `jge .Clamp_Upper`                  | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.Clamp_Upper`. If no, it simply goes on with the next line. |
| 59       | `mov eax, edx`                      | It copies the number in `edx` into `eax`. `edx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 60       | `.Clamp_Upper:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Clamp_Upper`. |
| 61       | `cmp eax, r8d`                      | It compares the number in `eax` (4 bytes) with the number in `r8d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 62       | `jle .Clamp_Done`                   | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.Clamp_Done`. If no, it simply goes on with the next line. |
| 63       | `mov eax, r8d`                      | It copies the number in `r8d` into `eax`. `r8d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 64       | `.Clamp_Done:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Clamp_Done`. |
| 65       | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 75       | `main:`                             | The function `main` begins here. What it does: Compares every result with the one that we expect. |
| 76       | `.main_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 77       | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 78       | `push r12`                          | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 79       | `push r13`                          | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 80       | `sub rsp, 32`                       | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 81       | `lea rbx, [Examples]`               | It works out the address of `Examples` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `mov r12d, COUNT`                   | It puts the number `COUNT` (that is 5) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 83       | `mov r13d, 0`                       | It puts the number 0 into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 84       | `.main_Next:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 85       | `mov ecx, [rbx]`                    | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 86       | `mov edx, [rbx+4]`                  | It goes to the memory at the address in `rbx` plus 4, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 87       | `mov r8d, [rbx+8]`                  | It goes to the memory at the address in `rbx` plus 8, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 88       | `call Clamp`                        | It calls the function `Clamp`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Clamp`. When `Clamp` is done, its `ret` comes back to the next line. What `Clamp` does: Keeps a number between two limits. |
| 89       | `cmp eax, [rbx+12]`                 | It compares the number in `eax` (4 bytes) with the number in memory at the address in `rbx` plus 12. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 90       | `je .main_Good`                     | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Good`. If no, it simply goes on with the next line. |
| 91       | `inc r13d`                          | It adds 1 to `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 92       | `lea rcx, [Text_Bad]`               | It works out the address of `Text_Bad` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `mov edx, [rbx]`                    | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 94       | `mov r8d, eax`                      | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 95       | `call printf`                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 96       | `.main_Good:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Good`. |
| 97       | `add rbx, SIZE`                     | It adds the number `SIZE` (that is 16) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 98       | `dec r12d`                          | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 99       | `jnz .main_Next`                    | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 100      | `lea rcx, [Text_Done]`              | It works out the address of `Text_Done` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 101      | `mov edx, COUNT`                    | It puts the number `COUNT` (that is 5) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 102      | `mov r8d, r13d`                     | It copies the number in `r13d` into `r8d`. `r13d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 103      | `call printf`                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 104      | `.main_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 105      | `mov eax, r13d`                     | It copies the number in `r13d` into `eax`. `r13d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 106      | `add rsp, 32`                       | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 107      | `pop r13`                           | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 108      | `pop r12`                           | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 109      | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 110      | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `tests` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK044
PS> nasm -f win64 tests.asm
PS> gcc tests.obj -o tests.exe
PS> gdb -q .\tests.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7061d1461 in main ()
(gdb) x/i $rip
=> 0x7ff7061d1461 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 44 tests
```

#### Step 1 of 100, line 77: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7061d1461 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7061d7170     140698936242544        r8  0x7cbd60           8174944              * rip    0x7ff7061d1462     <main+1>
  rbx 0x7ff7061d7040     140698936242240        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x7c87d0           8161232                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c87d0           8161232                es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7061d14d0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7061d7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7061d1461` and is now `0x7ff7061d1462`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 1d 06 f7 7f 00 00`. As a number that is `0x7ff7061d7040`.

#### Step 2 of 100, line 78: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7061d1462 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7061d7170     140698936242544        r8  0x7cbd60           8174944              * rip    0x7ff7061d1464     <main+3>
  rbx 0x7ff7061d7040     140698936242240        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x7c87d0           8161232                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c87d0           8161232                es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
0x5ffe88:    0x00007ff7061d10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7061d14d0    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7061d1462` and is now `0x7ff7061d1464`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 100, line 79: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7061d1464 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff7061d7170     140698936242544        r8  0x7cbd60           8174944              * rip    0x7ff7061d1466     <main+5>
  rbx 0x7ff7061d7040     140698936242240        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x7c87d0           8161232                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c87d0           8161232                es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7061d14d0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 8161232 (in hex `0x7c87d0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff7061d1464` and is now `0x7ff7061d1466`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `d0 87 7c 00 00 00 00 00`. As a number that is 8161232 (in hex `0x7c87d0`).

#### Step 4 of 100, line 80: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7061d1466 <main+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7061d7170     140698936242544        r8  0x7cbd60           8174944              * rip    0x7ff7061d146a     <main+9>
  rbx 0x7ff7061d7040     140698936242240        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x7c87d0           8161232                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c87d0           8161232                es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `rsp` held 6291056 (in hex `0x5ffe70`). The processor calculates 6291056 − 32 = 6291024 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe50`. `rip` was `0x7ff7061d1466` and is now `0x7ff7061d146a`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 100, line 81: `lea rbx, [Examples]`

*load address of the first example*

```text
(gdb) x/i $rip
=> 0x7ff7061d146a <main+9>:    lea    rbx,[rip+0x1b8f]        # 0x7ff7061d3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7061d7170     140698936242544        r8  0x7cbd60           8174944              * rip    0x7ff7061d1471     <main+16>
* rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x7c87d0           8161232                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c87d0           8161232                es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7061d3000` goes into `rbx`. This is the address of `Examples`.
- **Registers:**  `rbx` was `0x7ff7061d7040` and is now `0x7ff7061d3000`. `rip` was `0x7ff7061d146a` and is now `0x7ff7061d1471`. The instruction is 7 bytes long (`48 8d 1d 8f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 100, line 82: `mov r12d, COUNT`

*load the number of examples*

```text
(gdb) x/i $rip
=> 0x7ff7061d1471 <main+16>:    mov    r12d,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ff7061d7170     140698936242544        r8  0x7cbd60           8174944              * rip    0x7ff7061d1477     <main+22>
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x7c87d0           8161232                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c87d0           8161232                es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It puts the number `5` into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x5`. `rip` was `0x7ff7061d1471` and is now `0x7ff7061d1477`. The instruction is 6 bytes long (`41 bc 05 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 100, line 83: `mov r13d, 0`

*no mistake yet*

```text
(gdb) x/i $rip
=> 0x7ff7061d1477 <main+22>:    mov    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff7061d7170     140698936242544        r8  0x7cbd60           8174944              * rip    0x7ff7061d147d     <main.main_Next>
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x7c87d0           8161232                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It puts the number `0` into `r13d`. That fills 4 bytes. Before, `r13d` held `0x7c87d0`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x7c87d0` and is now `0x0`. `rip` was `0x7ff7061d1477` and is now `0x7ff7061d147d`. The instruction is 6 bytes long (`41 bd 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 100, line 85: `mov ecx, [rbx]`

*load the input*

```text
(gdb) x/i $rip
=> 0x7ff7061d147d <main.main_Next>:    mov    ecx,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff7061d3000
0x7ff7061d3000 <__data_start__>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7061d7170     140698936242544        r8  0x7cbd60           8174944              * rip    0x7ff7061d147f     <main.main_Next+2>
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
* rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x7c87d0           8161232                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3000
0x7ff7061d3000 <__data_start__>:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3000`. That is the address: `0x7ff7061d3000`. That is the place that we call `Examples`. It copies 4 bytes from the memory at `[rbx]` into `ecx`. The number is 50 (in hex `0x32`). Before, `ecx` held `1`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x32`. `rip` was `0x7ff7061d147d` and is now `0x7ff7061d147f`. The instruction is 2 bytes long (`8b 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3000` (`Examples`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 9 of 100, line 86: `mov edx, [rbx+4]`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d147f <main.main_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff7061d3004
0x7ff7061d3004 <__data_start__+4>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7061d7170     140698936242544        r8  0x7cbd60           8174944              * rip    0x7ff7061d1482     <main.main_Next+5>
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3004
0x7ff7061d3004 <__data_start__+4>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3000`. It calculates `rbx+0x4` and gets `0x7ff7061d3004`. That is the place that we call `Examples+4`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is `0`. Before, `edx` held `0x7c87d0`. That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7c87d0` and is now `0x0`. `rip` was `0x7ff7061d147f` and is now `0x7ff7061d1482`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3004` (`Examples+4`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 10 of 100, line 87: `mov r8d, [rbx+8]`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1482 <main.main_Next+5>:    mov    r8d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff7061d3008
0x7ff7061d3008 <__data_start__+8>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7061d7170     140698936242544      * r8  0x64               100                  * rip    0x7ff7061d1486     <main.main_Next+9>
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3008
0x7ff7061d3008 <__data_start__+8>:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3000`. It calculates `rbx+0x8` and gets `0x7ff7061d3008`. That is the place that we call `Examples+8`. It copies 4 bytes from the memory at `[rbx+8]` into `r8d`. The number is 100 (in hex `0x64`). Before, `r8d` held `0x7cbd60`. That old number is gone now. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7cbd60` and is now `0x64`. `rip` was `0x7ff7061d1482` and is now `0x7ff7061d1486`. The instruction is 4 bytes long (`44 8b 43 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3008` (`Examples+8`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 11 of 100, line 88: `call Clamp`

*try it*

```text
(gdb) x/i $rip
=> 0x7ff7061d1486 <main.main_Next+9>:    call   0x7ff7061d1450 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7061d7170     140698936242544        r8  0x64               100                  * rip    0x7ff7061d1450     <Clamp.Clamp_Start>
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7061d148b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7061d1486` and is now `0x7ff7061d1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `8b 14 1d 06 f7 7f 00 00`. As a number that is `0x7ff7061d148b`.

#### Step 12 of 100, line 55: `mov eax, ecx`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x7ff7061d1450 <Clamp.Clamp_Start>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d1452     <Clamp.Clamp_Lower>
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 50 (in hex `0x32`). Before, `eax` held `0x61d7170`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7061d7170` and is now `0x32`. `rip` was `0x7ff7061d1450` and is now `0x7ff7061d1452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 100, line 57: `cmp eax, edx`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1452 <Clamp.Clamp_Lower>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d1454     <Clamp.Clamp_Lower+…
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720              * eflags 0x202              [ IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** `cmp` compares `eax`, which holds 50 (in hex `0x32`), with `edx`, which holds `0`. Secretly it subtracts: 50 − 0 = 50. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d1452` and is now `0x7ff7061d1454`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 100, line 58: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x7ff7061d1454 <Clamp.Clamp_Lower+2>:    jge    0x7ff7061d1458 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d1458     <Clamp.Clamp_Upper>
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Upper`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d1454` and is now `0x7ff7061d1458`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 100, line 61: `cmp eax, r8d`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1458 <Clamp.Clamp_Upper>:    cmp    eax,r8d
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d145b     <Clamp.Clamp_Upper+…
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** `cmp` compares `eax`, which holds 50 (in hex `0x32`), with `r8d`, which holds 100 (in hex `0x64`). Secretly it subtracts: 50 − 100 = -50. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d1458` and is now `0x7ff7061d145b`. The instruction is 3 bytes long (`44 39 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 100, line 62: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x7ff7061d145b <Clamp.Clamp_Upper+3>:    jle    0x7ff7061d1460 <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d1460     <Clamp.Clamp_Done>
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720                eflags 0x293              [ CF AF SF IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d145b` and is now `0x7ff7061d1460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 100, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7061d1460 <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d148b     <main.main_Next+14>
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720                eflags 0x293              [ CF AF SF IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7061d148b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7061d1460` and is now `0x7ff7061d148b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `8b 14 1d 06 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 18 of 100, line 89: `cmp eax, [rbx+12]`

*compare with the right answer*

```text
(gdb) x/i $rip
=> 0x7ff7061d148b <main.main_Next+14>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x7ff7061d300c
0x7ff7061d300c <__data_start__+12>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d148e     <main.main_Next+17>
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720              * eflags 0x246              [ PF ZF IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d300c
0x7ff7061d300c <__data_start__+12>:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3000`. It calculates `rbx+0xc` and gets `0x7ff7061d300c`. That is the place that we call `Examples+12`. `cmp` compares `eax`, which holds 50 (in hex `0x32`), with the memory at `[rbx+12]`, which holds 50 (in hex `0x32`). Secretly it subtracts: 50 − 50 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d148b` and is now `0x7ff7061d148e`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d300c` (`Examples+12`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 19 of 100, line 90: `je .main_Good`

*branch if they are equal*

```text
(gdb) x/i $rip
=> 0x7ff7061d148e <main.main_Next+17>:    je     0x7ff7061d14a4 <main.main_Good>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d14a4     <main.main_Good>
  rbx 0x7ff7061d3000     140698936225792        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Good`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d148e` and is now `0x7ff7061d14a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 100, line 97: `add rbx, SIZE`

*go to the next example*

```text
(gdb) x/i $rip
=> 0x7ff7061d14a4 <main.main_Good>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d14a8     <main.main_Good+4>
* rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720              * eflags 0x202              [ IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `rbx` held `0x7ff7061d3000`. The processor calculates 0x7ff7061d3000 + 16 = 0x7ff7061d3010 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7061d3000` and is now `0x7ff7061d3010`. `rip` was `0x7ff7061d14a4` and is now `0x7ff7061d14a8`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 100, line 98: `dec r12d`

*one example less*

```text
(gdb) x/i $rip
=> 0x7ff7061d14a8 <main.main_Good+4>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d14ab     <main.main_Good+7>
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `r12d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r12` was `0x5` and is now `0x4`. `rip` was `0x7ff7061d14a8` and is now `0x7ff7061d14ab`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 100, line 99: `jnz .main_Next`

*repeat for all examples*

```text
(gdb) x/i $rip
=> 0x7ff7061d14ab <main.main_Good+7>:    jne    0x7ff7061d147d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d147d     <main.main_Next>
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x32               50                     r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7061d14ab` and is now `0x7ff7061d147d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 100, line 85: `mov ecx, [rbx]`

*load the input*

```text
(gdb) x/i $rip
=> 0x7ff7061d147d <main.main_Next>:    mov    ecx,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff7061d3010
0x7ff7061d3010 <__data_start__+16>:    0xff    0xff    0xff    0xff
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d147f     <main.main_Next+2>
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
* rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3010
0x7ff7061d3010 <__data_start__+16>:    0xff    0xff    0xff    0xff
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3010`. That is the address: `0x7ff7061d3010`. That is the place that we call `Examples+16`. It copies 4 bytes from the memory at `[rbx]` into `ecx`. The number is `0xffffffff` (with a sign that is -1). Before, `ecx` held 50 (in hex `0x32`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x32` and is now `0xffffffff`. `rip` was `0x7ff7061d147d` and is now `0x7ff7061d147f`. The instruction is 2 bytes long (`8b 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3010` (`Examples+16`): `ff ff ff ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xffffffff` (with a sign that is -1).

#### Step 24 of 100, line 86: `mov edx, [rbx+4]`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d147f <main.main_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff7061d3014
0x7ff7061d3014 <__data_start__+20>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d1482     <main.main_Next+5>
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3014
0x7ff7061d3014 <__data_start__+20>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3010`. It calculates `rbx+0x4` and gets `0x7ff7061d3014`. That is the place that we call `Examples+20`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7061d147f` and is now `0x7ff7061d1482`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3014` (`Examples+20`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 25 of 100, line 87: `mov r8d, [rbx+8]`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1482 <main.main_Next+5>:    mov    r8d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff7061d3018
0x7ff7061d3018 <__data_start__+24>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d1486     <main.main_Next+9>
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3018
0x7ff7061d3018 <__data_start__+24>:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3010`. It calculates `rbx+0x8` and gets `0x7ff7061d3018`. That is the place that we call `Examples+24`. It copies 4 bytes from the memory at `[rbx+8]` into `r8d`. The number is 100 (in hex `0x64`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7061d1482` and is now `0x7ff7061d1486`. The instruction is 4 bytes long (`44 8b 43 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3018` (`Examples+24`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 26 of 100, line 88: `call Clamp`

*try it*

```text
(gdb) x/i $rip
=> 0x7ff7061d1486 <main.main_Next+9>:    call   0x7ff7061d1450 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d1450     <Clamp.Clamp_Start>
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7061d148b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7061d1486` and is now `0x7ff7061d1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `8b 14 1d 06 f7 7f 00 00`. As a number that is `0x7ff7061d148b`.

#### Step 27 of 100, line 55: `mov eax, ecx`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x7ff7061d1450 <Clamp.Clamp_Start>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r8  0x64               100                  * rip    0x7ff7061d1452     <Clamp.Clamp_Lower>
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is `0xffffffff` (with a sign that is -1). Before, `eax` held 50 (in hex `0x32`). That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x32` and is now `0xffffffff`. `rip` was `0x7ff7061d1450` and is now `0x7ff7061d1452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 100, line 57: `cmp eax, edx`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1452 <Clamp.Clamp_Lower>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x64               100                  * rip    0x7ff7061d1454     <Clamp.Clamp_Lower+…
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720              * eflags 0x286              [ PF SF IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** `cmp` compares `eax`, which holds `0xffffffff` (with a sign that is -1), with `edx`, which holds `0`. Secretly it subtracts: -1 − 0 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d1452` and is now `0x7ff7061d1454`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 100, line 58: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x7ff7061d1454 <Clamp.Clamp_Lower+2>:    jge    0x7ff7061d1458 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x64               100                  * rip    0x7ff7061d1456     <Clamp.Clamp_Lower+…
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720                eflags 0x286              [ PF SF IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7061d1454` and is now `0x7ff7061d1456`. The instruction is 2 bytes long (`7d 02`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 100, line 59: `mov eax, edx`

*take the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1456 <Clamp.Clamp_Lower+4>:    mov    eax,edx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d1458     <Clamp.Clamp_Upper>
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720                eflags 0x286              [ PF SF IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It copies 4 bytes from `edx` into `eax`. The number is `0`. Before, `eax` held `0xffffffff` (with a sign that is -1). That old number is gone now. `edx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xffffffff` and is now `0x0`. `rip` was `0x7ff7061d1456` and is now `0x7ff7061d1458`. The instruction is 2 bytes long (`89 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 100, line 61: `cmp eax, r8d`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1458 <Clamp.Clamp_Upper>:    cmp    eax,r8d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d145b     <Clamp.Clamp_Upper+…
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** `cmp` compares `eax`, which holds `0`, with `r8d`, which holds 100 (in hex `0x64`). Secretly it subtracts: 0 − 100 = -100. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d1458` and is now `0x7ff7061d145b`. The instruction is 3 bytes long (`44 39 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 100, line 62: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x7ff7061d145b <Clamp.Clamp_Upper+3>:    jle    0x7ff7061d1460 <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d1460     <Clamp.Clamp_Done>
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d145b` and is now `0x7ff7061d1460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 100, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7061d1460 <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d148b     <main.main_Next+14>
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7061d148b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7061d1460` and is now `0x7ff7061d148b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `8b 14 1d 06 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 34 of 100, line 89: `cmp eax, [rbx+12]`

*compare with the right answer*

```text
(gdb) x/i $rip
=> 0x7ff7061d148b <main.main_Next+14>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x7ff7061d301c
0x7ff7061d301c <__data_start__+28>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d148e     <main.main_Next+17>
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720              * eflags 0x246              [ PF ZF IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d301c
0x7ff7061d301c <__data_start__+28>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3010`. It calculates `rbx+0xc` and gets `0x7ff7061d301c`. That is the place that we call `Examples+28`. `cmp` compares `eax`, which holds `0`, with the memory at `[rbx+12]`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d148b` and is now `0x7ff7061d148e`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d301c` (`Examples+28`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 35 of 100, line 90: `je .main_Good`

*branch if they are equal*

```text
(gdb) x/i $rip
=> 0x7ff7061d148e <main.main_Next+17>:    je     0x7ff7061d14a4 <main.main_Good>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d14a4     <main.main_Good>
  rbx 0x7ff7061d3010     140698936225808        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Good`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d148e` and is now `0x7ff7061d14a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 100, line 97: `add rbx, SIZE`

*go to the next example*

```text
(gdb) x/i $rip
=> 0x7ff7061d14a4 <main.main_Good>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d14a8     <main.main_Good+4>
* rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720              * eflags 0x202              [ IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `rbx` held `0x7ff7061d3010`. The processor calculates 0x7ff7061d3010 + 16 = 0x7ff7061d3020 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7061d3010` and is now `0x7ff7061d3020`. `rip` was `0x7ff7061d14a4` and is now `0x7ff7061d14a8`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 100, line 98: `dec r12d`

*one example less*

```text
(gdb) x/i $rip
=> 0x7ff7061d14a8 <main.main_Good+4>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d14ab     <main.main_Good+7>
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720              * eflags 0x206              [ PF IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x7ff7061d14a8` and is now `0x7ff7061d14ab`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 100, line 99: `jnz .main_Next`

*repeat for all examples*

```text
(gdb) x/i $rip
=> 0x7ff7061d14ab <main.main_Good+7>:    jne    0x7ff7061d147d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d147d     <main.main_Next>
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0xffffffff         4294967295             r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7061d14ab` and is now `0x7ff7061d147d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 100, line 85: `mov ecx, [rbx]`

*load the input*

```text
(gdb) x/i $rip
=> 0x7ff7061d147d <main.main_Next>:    mov    ecx,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff7061d3020
0x7ff7061d3020 <__data_start__+32>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d147f     <main.main_Next+2>
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3020
0x7ff7061d3020 <__data_start__+32>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3020`. That is the address: `0x7ff7061d3020`. That is the place that we call `Examples+32`. It copies 4 bytes from the memory at `[rbx]` into `ecx`. The number is `0`. Before, `ecx` held `0xffffffff` (with a sign that is -1). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0xffffffff` and is now `0x0`. `rip` was `0x7ff7061d147d` and is now `0x7ff7061d147f`. The instruction is 2 bytes long (`8b 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3020` (`Examples+32`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 40 of 100, line 86: `mov edx, [rbx+4]`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d147f <main.main_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff7061d3024
0x7ff7061d3024 <__data_start__+36>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d1482     <main.main_Next+5>
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3024
0x7ff7061d3024 <__data_start__+36>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3020`. It calculates `rbx+0x4` and gets `0x7ff7061d3024`. That is the place that we call `Examples+36`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7061d147f` and is now `0x7ff7061d1482`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3024` (`Examples+36`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 41 of 100, line 87: `mov r8d, [rbx+8]`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1482 <main.main_Next+5>:    mov    r8d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff7061d3028
0x7ff7061d3028 <__data_start__+40>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d1486     <main.main_Next+9>
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3028
0x7ff7061d3028 <__data_start__+40>:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3020`. It calculates `rbx+0x8` and gets `0x7ff7061d3028`. That is the place that we call `Examples+40`. It copies 4 bytes from the memory at `[rbx+8]` into `r8d`. The number is 100 (in hex `0x64`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7061d1482` and is now `0x7ff7061d1486`. The instruction is 4 bytes long (`44 8b 43 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3028` (`Examples+40`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 42 of 100, line 88: `call Clamp`

*try it*

```text
(gdb) x/i $rip
=> 0x7ff7061d1486 <main.main_Next+9>:    call   0x7ff7061d1450 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d1450     <Clamp.Clamp_Start>
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7061d148b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7061d1486` and is now `0x7ff7061d1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `8b 14 1d 06 f7 7f 00 00`. As a number that is `0x7ff7061d148b`.

#### Step 43 of 100, line 55: `mov eax, ecx`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x7ff7061d1450 <Clamp.Clamp_Start>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d1452     <Clamp.Clamp_Lower>
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7061d1450` and is now `0x7ff7061d1452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 100, line 57: `cmp eax, edx`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1452 <Clamp.Clamp_Lower>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d1454     <Clamp.Clamp_Lower+…
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** `cmp` compares `eax`, which holds `0`, with `edx`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d1452` and is now `0x7ff7061d1454`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 100, line 58: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x7ff7061d1454 <Clamp.Clamp_Lower+2>:    jge    0x7ff7061d1458 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d1458     <Clamp.Clamp_Upper>
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Upper`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d1454` and is now `0x7ff7061d1458`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 100, line 61: `cmp eax, r8d`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1458 <Clamp.Clamp_Upper>:    cmp    eax,r8d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d145b     <Clamp.Clamp_Upper+…
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** `cmp` compares `eax`, which holds `0`, with `r8d`, which holds 100 (in hex `0x64`). Secretly it subtracts: 0 − 100 = -100. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d1458` and is now `0x7ff7061d145b`. The instruction is 3 bytes long (`44 39 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 100, line 62: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x7ff7061d145b <Clamp.Clamp_Upper+3>:    jle    0x7ff7061d1460 <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d1460     <Clamp.Clamp_Done>
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d145b` and is now `0x7ff7061d1460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 100, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7061d1460 <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d148b     <main.main_Next+14>
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7061d148b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7061d1460` and is now `0x7ff7061d148b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `8b 14 1d 06 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 49 of 100, line 89: `cmp eax, [rbx+12]`

*compare with the right answer*

```text
(gdb) x/i $rip
=> 0x7ff7061d148b <main.main_Next+14>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x7ff7061d302c
0x7ff7061d302c <__data_start__+44>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d148e     <main.main_Next+17>
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d302c
0x7ff7061d302c <__data_start__+44>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3020`. It calculates `rbx+0xc` and gets `0x7ff7061d302c`. That is the place that we call `Examples+44`. `cmp` compares `eax`, which holds `0`, with the memory at `[rbx+12]`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d148b` and is now `0x7ff7061d148e`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d302c` (`Examples+44`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 50 of 100, line 90: `je .main_Good`

*branch if they are equal*

```text
(gdb) x/i $rip
=> 0x7ff7061d148e <main.main_Next+17>:    je     0x7ff7061d14a4 <main.main_Good>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d14a4     <main.main_Good>
  rbx 0x7ff7061d3020     140698936225824        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Good`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d148e` and is now `0x7ff7061d14a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 100, line 97: `add rbx, SIZE`

*go to the next example*

```text
(gdb) x/i $rip
=> 0x7ff7061d14a4 <main.main_Good>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d14a8     <main.main_Good+4>
* rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720              * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `rbx` held `0x7ff7061d3020`. The processor calculates 0x7ff7061d3020 + 16 = 0x7ff7061d3030 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7061d3020` and is now `0x7ff7061d3030`. `rip` was `0x7ff7061d14a4` and is now `0x7ff7061d14a8`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 100, line 98: `dec r12d`

*one example less*

```text
(gdb) x/i $rip
=> 0x7ff7061d14a8 <main.main_Good+4>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d14ab     <main.main_Good+7>
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x7ff7061d14a8` and is now `0x7ff7061d14ab`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 100, line 99: `jnz .main_Next`

*repeat for all examples*

```text
(gdb) x/i $rip
=> 0x7ff7061d14ab <main.main_Good+7>:    jne    0x7ff7061d147d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d147d     <main.main_Next>
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7061d14ab` and is now `0x7ff7061d147d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 100, line 85: `mov ecx, [rbx]`

*load the input*

```text
(gdb) x/i $rip
=> 0x7ff7061d147d <main.main_Next>:    mov    ecx,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff7061d3030
0x7ff7061d3030 <__data_start__+48>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d147f     <main.main_Next+2>
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
* rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3030
0x7ff7061d3030 <__data_start__+48>:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3030`. That is the address: `0x7ff7061d3030`. That is the place that we call `Examples+48`. It copies 4 bytes from the memory at `[rbx]` into `ecx`. The number is 100 (in hex `0x64`). Before, `ecx` held `0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x64`. `rip` was `0x7ff7061d147d` and is now `0x7ff7061d147f`. The instruction is 2 bytes long (`8b 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3030` (`Examples+48`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 55 of 100, line 86: `mov edx, [rbx+4]`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d147f <main.main_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff7061d3034
0x7ff7061d3034 <__data_start__+52>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d1482     <main.main_Next+5>
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3034
0x7ff7061d3034 <__data_start__+52>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3030`. It calculates `rbx+0x4` and gets `0x7ff7061d3034`. That is the place that we call `Examples+52`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7061d147f` and is now `0x7ff7061d1482`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3034` (`Examples+52`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 56 of 100, line 87: `mov r8d, [rbx+8]`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1482 <main.main_Next+5>:    mov    r8d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff7061d3038
0x7ff7061d3038 <__data_start__+56>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d1486     <main.main_Next+9>
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3038
0x7ff7061d3038 <__data_start__+56>:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3030`. It calculates `rbx+0x8` and gets `0x7ff7061d3038`. That is the place that we call `Examples+56`. It copies 4 bytes from the memory at `[rbx+8]` into `r8d`. The number is 100 (in hex `0x64`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7061d1482` and is now `0x7ff7061d1486`. The instruction is 4 bytes long (`44 8b 43 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3038` (`Examples+56`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 57 of 100, line 88: `call Clamp`

*try it*

```text
(gdb) x/i $rip
=> 0x7ff7061d1486 <main.main_Next+9>:    call   0x7ff7061d1450 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x64               100                  * rip    0x7ff7061d1450     <Clamp.Clamp_Start>
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7061d148b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7061d1486` and is now `0x7ff7061d1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `8b 14 1d 06 f7 7f 00 00`. As a number that is `0x7ff7061d148b`.

#### Step 58 of 100, line 55: `mov eax, ecx`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x7ff7061d1450 <Clamp.Clamp_Start>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d1452     <Clamp.Clamp_Lower>
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 100 (in hex `0x64`). Before, `eax` held `0`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x64`. `rip` was `0x7ff7061d1450` and is now `0x7ff7061d1452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 100, line 57: `cmp eax, edx`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1452 <Clamp.Clamp_Lower>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d1454     <Clamp.Clamp_Lower+…
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** `cmp` compares `eax`, which holds 100 (in hex `0x64`), with `edx`, which holds `0`. Secretly it subtracts: 100 − 0 = 100. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d1452` and is now `0x7ff7061d1454`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 100, line 58: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x7ff7061d1454 <Clamp.Clamp_Lower+2>:    jge    0x7ff7061d1458 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d1458     <Clamp.Clamp_Upper>
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Upper`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d1454` and is now `0x7ff7061d1458`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 100, line 61: `cmp eax, r8d`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1458 <Clamp.Clamp_Upper>:    cmp    eax,r8d
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d145b     <Clamp.Clamp_Upper+…
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720              * eflags 0x246              [ PF ZF IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** `cmp` compares `eax`, which holds 100 (in hex `0x64`), with `r8d`, which holds 100 (in hex `0x64`). Secretly it subtracts: 100 − 100 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d1458` and is now `0x7ff7061d145b`. The instruction is 3 bytes long (`44 39 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 100, line 62: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x7ff7061d145b <Clamp.Clamp_Upper+3>:    jle    0x7ff7061d1460 <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d1460     <Clamp.Clamp_Done>
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d145b` and is now `0x7ff7061d1460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 100, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7061d1460 <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d148b     <main.main_Next+14>
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7061d148b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7061d1460` and is now `0x7ff7061d148b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `8b 14 1d 06 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 64 of 100, line 89: `cmp eax, [rbx+12]`

*compare with the right answer*

```text
(gdb) x/i $rip
=> 0x7ff7061d148b <main.main_Next+14>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x7ff7061d303c
0x7ff7061d303c <__data_start__+60>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d148e     <main.main_Next+17>
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d303c
0x7ff7061d303c <__data_start__+60>:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3030`. It calculates `rbx+0xc` and gets `0x7ff7061d303c`. That is the place that we call `Examples+60`. `cmp` compares `eax`, which holds 100 (in hex `0x64`), with the memory at `[rbx+12]`, which holds 100 (in hex `0x64`). Secretly it subtracts: 100 − 100 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d148b` and is now `0x7ff7061d148e`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d303c` (`Examples+60`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 65 of 100, line 90: `je .main_Good`

*branch if they are equal*

```text
(gdb) x/i $rip
=> 0x7ff7061d148e <main.main_Next+17>:    je     0x7ff7061d14a4 <main.main_Good>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d14a4     <main.main_Good>
  rbx 0x7ff7061d3030     140698936225840        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Good`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d148e` and is now `0x7ff7061d14a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 100, line 97: `add rbx, SIZE`

*go to the next example*

```text
(gdb) x/i $rip
=> 0x7ff7061d14a4 <main.main_Good>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d14a8     <main.main_Good+4>
* rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720              * eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `rbx` held `0x7ff7061d3030`. The processor calculates 0x7ff7061d3030 + 16 = 0x7ff7061d3040 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7061d3030` and is now `0x7ff7061d3040`. `rip` was `0x7ff7061d14a4` and is now `0x7ff7061d14a8`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 100, line 98: `dec r12d`

*one example less*

```text
(gdb) x/i $rip
=> 0x7ff7061d14a8 <main.main_Good+4>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d14ab     <main.main_Good+7>
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x7ff7061d14a8` and is now `0x7ff7061d14ab`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 100, line 99: `jnz .main_Next`

*repeat for all examples*

```text
(gdb) x/i $rip
=> 0x7ff7061d14ab <main.main_Good+7>:    jne    0x7ff7061d147d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d147d     <main.main_Next>
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x64               100                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7061d14ab` and is now `0x7ff7061d147d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 100, line 85: `mov ecx, [rbx]`

*load the input*

```text
(gdb) x/i $rip
=> 0x7ff7061d147d <main.main_Next>:    mov    ecx,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff7061d3040
0x7ff7061d3040 <__data_start__+64>:    0x65    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d147f     <main.main_Next+2>
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
* rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3040
0x7ff7061d3040 <__data_start__+64>:    0x65    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3040`. That is the address: `0x7ff7061d3040`. That is the place that we call `Examples+64`. It copies 4 bytes from the memory at `[rbx]` into `ecx`. The number is 101 (in hex `0x65`). Before, `ecx` held 100 (in hex `0x64`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x64` and is now `0x65`. `rip` was `0x7ff7061d147d` and is now `0x7ff7061d147f`. The instruction is 2 bytes long (`8b 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3040` (`Examples+64`): `65 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 101 (in hex `0x65`).

#### Step 70 of 100, line 86: `mov edx, [rbx+4]`

*load the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d147f <main.main_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff7061d3044
0x7ff7061d3044 <__data_start__+68>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d1482     <main.main_Next+5>
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3044
0x7ff7061d3044 <__data_start__+68>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3040`. It calculates `rbx+0x4` and gets `0x7ff7061d3044`. That is the place that we call `Examples+68`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7061d147f` and is now `0x7ff7061d1482`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3044` (`Examples+68`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 71 of 100, line 87: `mov r8d, [rbx+8]`

*load the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1482 <main.main_Next+5>:    mov    r8d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x7ff7061d3048
0x7ff7061d3048 <__data_start__+72>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d1486     <main.main_Next+9>
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3048
0x7ff7061d3048 <__data_start__+72>:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3040`. It calculates `rbx+0x8` and gets `0x7ff7061d3048`. That is the place that we call `Examples+72`. It copies 4 bytes from the memory at `[rbx+8]` into `r8d`. The number is 100 (in hex `0x64`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7061d1482` and is now `0x7ff7061d1486`. The instruction is 4 bytes long (`44 8b 43 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3048` (`Examples+72`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 72 of 100, line 88: `call Clamp`

*try it*

```text
(gdb) x/i $rip
=> 0x7ff7061d1486 <main.main_Next+9>:    call   0x7ff7061d1450 <Clamp.Clamp_Start>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d1450     <Clamp.Clamp_Start>
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7061d148b`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Clamp`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7061d1486` and is now `0x7ff7061d1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `8b 14 1d 06 f7 7f 00 00`. As a number that is `0x7ff7061d148b`.

#### Step 73 of 100, line 55: `mov eax, ecx`

*begin with the number*

```text
(gdb) x/i $rip
=> 0x7ff7061d1450 <Clamp.Clamp_Start>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x65               101                    r8  0x64               100                  * rip    0x7ff7061d1452     <Clamp.Clamp_Lower>
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 101 (in hex `0x65`). Before, `eax` held 100 (in hex `0x64`). That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x64` and is now `0x65`. `rip` was `0x7ff7061d1450` and is now `0x7ff7061d1452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 100, line 57: `cmp eax, edx`

*compare with the lower limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1452 <Clamp.Clamp_Lower>:    cmp    eax,edx
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x64               100                  * rip    0x7ff7061d1454     <Clamp.Clamp_Lower+…
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720              * eflags 0x206              [ PF IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with `edx`, which holds `0`. Secretly it subtracts: 101 − 0 = 101. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d1452` and is now `0x7ff7061d1454`. The instruction is 2 bytes long (`39 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 100, line 58: `jge .Clamp_Upper`

*branch if it is not too small*

```text
(gdb) x/i $rip
=> 0x7ff7061d1454 <Clamp.Clamp_Lower+2>:    jge    0x7ff7061d1458 <Clamp.Clamp_Upper>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x64               100                  * rip    0x7ff7061d1458     <Clamp.Clamp_Upper>
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720                eflags 0x206              [ PF IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Clamp_Upper`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d1454` and is now `0x7ff7061d1458`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 100, line 61: `cmp eax, r8d`

*compare with the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d1458 <Clamp.Clamp_Upper>:    cmp    eax,r8d
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x64               100                  * rip    0x7ff7061d145b     <Clamp.Clamp_Upper+…
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720              * eflags 0x202              [ IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** `cmp` compares `eax`, which holds 101 (in hex `0x65`), with `r8d`, which holds 100 (in hex `0x64`). Secretly it subtracts: 101 − 100 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d1458` and is now `0x7ff7061d145b`. The instruction is 3 bytes long (`44 39 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 100, line 62: `jle .Clamp_Done`

*branch if it is not too large*

```text
(gdb) x/i $rip
=> 0x7ff7061d145b <Clamp.Clamp_Upper+3>:    jle    0x7ff7061d1460 <Clamp.Clamp_Done>
(gdb) stepi
(gdb) info registers
  rax 0x65               101                    r8  0x64               100                  * rip    0x7ff7061d145d     <Clamp.Clamp_Upper+…
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7061d145b` and is now `0x7ff7061d145d`. The instruction is 2 bytes long (`7e 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 100, line 63: `mov eax, r8d`

*take the upper limit*

```text
(gdb) x/i $rip
=> 0x7ff7061d145d <Clamp.Clamp_Upper+5>:    mov    eax,r8d
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d1460     <Clamp.Clamp_Done>
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7061d148b    0x00007ff7061d7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000007c87d0
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
```

- **What:** It copies 4 bytes from `r8d` into `eax`. The number is 100 (in hex `0x64`). Before, `eax` held 101 (in hex `0x65`). That old number is gone now. `r8d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x65` and is now `0x64`. `rip` was `0x7ff7061d145d` and is now `0x7ff7061d1460`. The instruction is 3 bytes long (`44 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 100, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7061d1460 <Clamp.Clamp_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d148b     <main.main_Next+14>
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720                eflags 0x202              [ IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7061d148b`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7061d1460` and is now `0x7ff7061d148b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `8b 14 1d 06 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 80 of 100, line 89: `cmp eax, [rbx+12]`

*compare with the right answer*

```text
(gdb) x/i $rip
=> 0x7ff7061d148b <main.main_Next+14>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x7ff7061d304c
0x7ff7061d304c <__data_start__+76>:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d148e     <main.main_Next+17>
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720              * eflags 0x246              [ PF ZF IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d304c
0x7ff7061d304c <__data_start__+76>:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3040`. It calculates `rbx+0xc` and gets `0x7ff7061d304c`. That is the place that we call `Examples+76`. `cmp` compares `eax`, which holds 100 (in hex `0x64`), with the memory at `[rbx+12]`, which holds 100 (in hex `0x64`). Secretly it subtracts: 100 − 100 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7061d148b` and is now `0x7ff7061d148e`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d304c` (`Examples+76`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 81 of 100, line 90: `je .main_Good`

*branch if they are equal*

```text
(gdb) x/i $rip
=> 0x7ff7061d148e <main.main_Next+17>:    je     0x7ff7061d14a4 <main.main_Good>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d14a4     <main.main_Good>
  rbx 0x7ff7061d3040     140698936225856        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Good`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7061d148e` and is now `0x7ff7061d14a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 100, line 97: `add rbx, SIZE`

*go to the next example*

```text
(gdb) x/i $rip
=> 0x7ff7061d14a4 <main.main_Good>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d14a8     <main.main_Good+4>
* rbx 0x7ff7061d3050     140698936225872        r9  0x7cd008           8179720              * eflags 0x206              [ PF IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `rbx` held `0x7ff7061d3040`. The processor calculates 0x7ff7061d3040 + 16 = 0x7ff7061d3050 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7061d3040` and is now `0x7ff7061d3050`. `rip` was `0x7ff7061d14a4` and is now `0x7ff7061d14a8`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 100, line 98: `dec r12d`

*one example less*

```text
(gdb) x/i $rip
=> 0x7ff7061d14a8 <main.main_Good+4>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d14ab     <main.main_Good+7>
  rbx 0x7ff7061d3050     140698936225872        r9  0x7cd008           8179720              * eflags 0x246              [ PF ZF IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff7061d14a8` and is now `0x7ff7061d14ab`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 100, line 99: `jnz .main_Next`

*repeat for all examples*

```text
(gdb) x/i $rip
=> 0x7ff7061d14ab <main.main_Good+7>:    jne    0x7ff7061d147d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d14ad     <main.main_Good+9>
  rbx 0x7ff7061d3050     140698936225872        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
  rcx 0x65               101                    r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7061d14ab` and is now `0x7ff7061d14ad`. The instruction is 2 bytes long (`75 d0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 100, line 100: `lea rcx, [Text_Done]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7061d14ad <main.main_Good+9>:    lea    rcx,[rip+0x1bb0]        # 0x7ff7061d3064 <Text_Done>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d14b4     <main.main_Good+16>
  rbx 0x7ff7061d3050     140698936225872        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7061d3064     140698936225892        r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7061d3064` goes into `rcx`. This is the address of `Text_Done`.
- **Registers:**  `rcx` was `0x65` and is now `0x7ff7061d3064`. `rip` was `0x7ff7061d14ad` and is now `0x7ff7061d14b4`. The instruction is 7 bytes long (`48 8d 0d b0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 100, line 101: `mov edx, COUNT`

*load the number of tests*

```text
(gdb) x/i $rip
=> 0x7ff7061d14b4 <main.main_Good+16>:    mov    edx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r8  0x64               100                  * rip    0x7ff7061d14b9     <main.main_Good+21>
  rbx 0x7ff7061d3050     140698936225872        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7061d3064     140698936225892        r10 0xdba2dddd329      15093284590377         cs     0x33               51
* rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It puts the number `5` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x5`. `rip` was `0x7ff7061d14b4` and is now `0x7ff7061d14b9`. The instruction is 5 bytes long (`ba 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 100, line 102: `mov r8d, r13d`

*load the mistakes*

```text
(gdb) x/i $rip
=> 0x7ff7061d14b9 <main.main_Good+21>:    mov    r8d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x64               100                  * r8  0x0                0                    * rip    0x7ff7061d14bc     <main.main_Good+24>
  rbx 0x7ff7061d3050     140698936225872        r9  0x7cd008           8179720                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7061d3064     140698936225892        r10 0xdba2dddd329      15093284590377         cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It copies 4 bytes from `r13d` into `r8d`. The number is `0`. Before, `r8d` held 100 (in hex `0x64`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x64` and is now `0x0`. `rip` was `0x7ff7061d14b9` and is now `0x7ff7061d14bc`. The instruction is 3 bytes long (`45 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 100, line 103: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7061d14bc <main.main_Good+24>:    call   0x7ff7061d2620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7061d14c1     <main.main_Pop_Regi…
  rbx 0x7ff7061d3050     140698936225872      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000005
0x5ffe60:    0x0000000000000000    0x00000000007cd008
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x64` and is now `0x14`. `rcx` was `0x7ff7061d3064` and is now `0x5ffda0`. `rdx` was `0x5` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x7cd008` and is now `0x2042`. `r10` was `0xdba2dddd329` and is now `0x5ffa6f`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff7061d14bc` and is now `0x7ff7061d14c1`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 89 of 100, line 105: `mov eax, r13d`

*load the mistakes*

```text
(gdb) x/i $rip
=> 0x7ff7061d14c1 <main.main_Pop_Registers>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7061d14c4     <main.main_Pop_Regi…
  rbx 0x7ff7061d3050     140698936225872        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000005
0x5ffe60:    0x0000000000000000    0x00000000007cd008
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is `0`. Before, `eax` held 20 (in hex `0x14`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x7ff7061d14c1` and is now `0x7ff7061d14c4`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 100, line 106: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7061d14c4 <main.main_Pop_Registers+3>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7061d14c8     <main.main_Pop_Regi…
  rbx 0x7ff7061d3050     140698936225872        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x00000000007c87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7061d14d0
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 32 = 6291056 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe70`. `rip` was `0x7ff7061d14c4` and is now `0x7ff7061d14c8`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 91 of 100, line 107: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7061d14c8 <main.main_Pop_Registers+7>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7061d14ca     <main.main_Pop_Regi…
  rbx 0x7ff7061d3050     140698936225872        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                   * r13 0x7c87d0           8161232                es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7061d7040
0x5ffe88:    0x00007ff7061d10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7061d14d0    0x00000000005ffedc
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 8161232 (in hex `0x7c87d0`). Then `rsp` becomes 8 larger: `0x5ffe70` becomes `0x5ffe78`.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe78`. `r13` was `0x0` and is now `0x7c87d0`. `rip` was `0x7ff7061d14c8` and is now `0x7ff7061d14ca`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe70`. There stood `d0 87 7c 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 92 of 100, line 108: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7061d14ca <main.main_Pop_Registers+9>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7061d14cc     <main.main_Pop_Regi…
  rbx 0x7ff7061d3050     140698936225872        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c87d0           8161232                es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7061d14d0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff7061d14ca` and is now `0x7ff7061d14cc`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 93 of 100, line 109: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7061d14cc <main.main_Pop_Registers+11>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7061d14cd     <main.main_Pop_Regi…
* rbx 0x7ff7061d7040     140698936242240        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c87d0           8161232                es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7061d10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7061d14d0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7061d7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x7ff7061d3050` and is now `0x7ff7061d7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7061d14cc` and is now `0x7ff7061d14cd`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 1d 06 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 94 of 100, line 110: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7061d14cd <main.main_Pop_Registers+12>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7061d10c9     <__tmainCRTStartup+…
  rbx 0x7ff7061d7040     140698936242240        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c87d0           8161232                es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7cbce0           8174816                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7061d14d0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7061d10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7061d14cd` and is now `0x7ff7061d10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 1d 06 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+45
(gdb) continue
(gdb) set $eflags ^= 0x40
```

#### Step 95 of 100, line 90: `je .main_Good`

*branch if they are equal*

```text
(gdb) x/i $rip
=> 0x7ff7061d148e <main.main_Next+17>:    je     0x7ff7061d14a4 <main.main_Good>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d1490     <main.main_Next+19>
  rbx 0x7ff7061d3000     140698936225792        r9  0xed008            970760                 eflags 0x206              [ PF IF ]
  rcx 0x32               50                     r10 0xb0210921b09b     193655933612187        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xebce0            965856                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000000e87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7061d148e` and is now `0x7ff7061d1490`. The instruction is 2 bytes long (`74 14`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 100, line 91: `inc r13d`

*count the mistake*

```text
(gdb) x/i $rip
=> 0x7ff7061d1490 <main.main_Next+19>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d1493     <main.main_Next+22>
  rbx 0x7ff7061d3000     140698936225792        r9  0xed008            970760               * eflags 0x202              [ IF ]
  rcx 0x32               50                     r10 0xb0210921b09b     193655933612187        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                   * r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xebce0            965856                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000000e87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x7ff7061d1490` and is now `0x7ff7061d1493`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 100, line 92: `lea rcx, [Text_Bad]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7061d1493 <main.main_Next+22>:    lea    rcx,[rip+0x1bb6]        # 0x7ff7061d3050 <Text_Bad>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d149a     <main.main_Next+29>
  rbx 0x7ff7061d3000     140698936225792        r9  0xed008            970760                 eflags 0x202              [ IF ]
* rcx 0x7ff7061d3050     140698936225872        r10 0xb0210921b09b     193655933612187        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xebce0            965856                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000000e87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7061d3050` goes into `rcx`. This is the address of `Text_Bad`.
- **Registers:**  `rcx` was `0x32` and is now `0x7ff7061d3050`. `rip` was `0x7ff7061d1493` and is now `0x7ff7061d149a`. The instruction is 7 bytes long (`48 8d 0d b6 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 100, line 93: `mov edx, [rbx]`

*load the input*

```text
(gdb) x/i $rip
=> 0x7ff7061d149a <main.main_Next+29>:    mov    edx,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff7061d3000
0x7ff7061d3000 <__data_start__>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x64               100                  * rip    0x7ff7061d149c     <main.main_Next+31>
  rbx 0x7ff7061d3000     140698936225792        r9  0xed008            970760                 eflags 0x202              [ IF ]
  rcx 0x7ff7061d3050     140698936225872        r10 0xb0210921b09b     193655933612187        cs     0x33               51
* rdx 0x32               50                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xebce0            965856                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000000e87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
(gdb) x/4xb 0x7ff7061d3000
0x7ff7061d3000 <__data_start__>:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7061d3000`. That is the address: `0x7ff7061d3000`. That is the place that we call `Examples`. It copies 4 bytes from the memory at `[rbx]` into `edx`. The number is 50 (in hex `0x32`). Before, `edx` held `0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x32`. `rip` was `0x7ff7061d149a` and is now `0x7ff7061d149c`. The instruction is 2 bytes long (`8b 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7061d3000` (`Examples`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 99 of 100, line 94: `mov r8d, eax`

*load the wrong answer*

```text
(gdb) x/i $rip
=> 0x7ff7061d149c <main.main_Next+31>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x32               50                   * r8  0x32               50                   * rip    0x7ff7061d149f     <main.main_Next+34>
  rbx 0x7ff7061d3000     140698936225792        r9  0xed008            970760                 eflags 0x202              [ IF ]
  rcx 0x7ff7061d3050     140698936225872        r10 0xb0210921b09b     193655933612187        cs     0x33               51
  rdx 0x32               50                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xebce0            965856                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000000e87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 50 (in hex `0x32`). Before, `r8d` held 100 (in hex `0x64`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x64` and is now `0x32`. `rip` was `0x7ff7061d149c` and is now `0x7ff7061d149f`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 100, line 95: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7061d149f <main.main_Next+34>:    call   0x7ff7061d2620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7061d14a4     <main.main_Good>
  rbx 0x7ff7061d3000     140698936225792      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7061d7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0xebce0            965856                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7061d7040    0x0000000000000032
0x5ffe60:    0x0000000000000032    0x00000000000ed008
0x5ffe70:    0x00000000000e87d0    0x0000000000000001
0x5ffe80:    0x00007ff7061d7040    0x00007ff7061d10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x32` and is now `0x13`. `rcx` was `0x7ff7061d3050` and is now `0x5ffda0`. `rdx` was `0x32` and is now `0x10000`. `r8` was `0x32` and is now `0x7ffffffffffffffc`. `r9` was `0xed008` and is now `0x2042`. `r10` was `0xb0210921b09b` and is now `0x5ffa6e`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff7061d149f` and is now `0x7ff7061d14a4`. The instruction is 5 bytes long (`e8 7c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

---

## More Programs

The extra book [32-bugs.pdf](../textbook/steps/32-bugs.pdf) shows the steps of the other programs of this chapter, too: `beeps_fixed` (55), `counted` (26), `half` (4), `half_fixed` (4), `highest` (22), `highest_fixed` (21), `pointer_fixed` (3), `price` (5), `price_fixed` (4), `twins` (42), `twins_fixed` (18).

[Back to Week 44](WEEK044.md)
