# Week 12a: Every Line and Every Step in GDB

This is the second notebook of [Week 12](WEEK012.md), *Speed: Caches, Pipelines and Why Memory Is Slow*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `speed.asm`: the source code

```nasm
;
; FILE: speed.asm
;
; DESCRIPTION:
; Measures how long the processor waits for near and far memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern malloc                                                   ; gets memory from the heap
extern memset                                                   ; fills memory with one byte
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

ROOM                          equ 0x10000000                    ; 256 million bytes
NEAR_MASK                     equ 0x3FFF                        ; stay inside 16,384 bytes
FAR_MASK                      equ ROOM-1                        ; use all of it
NEAR_STEP                     equ 64                            ; way to the next place
FAR_STEP                      equ 262336                        ; way to a place that is far away
READS                         equ 4000000                       ; number of reads

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%s memory: %d ticks for each read", 10, 0          ; line for one result
Word_Near:
  db        "near", 0                                           ; name of the first test
Word_Far:
  db        "far ", 0                                           ; name of the second test

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Measures the time of many reads.
;
; @details Each address needs the number of the last read, so the processor has to wait for it.
;
; @param   rbx  address of the memory
; @param   r12d  way to the next place
; @param   r13d  mask that keeps the place inside
; @retval  eax  ticks for each read
;
Measure:
.Measure_Start:
  rdtsc                                                         ; read the clock into edx and eax
  shl       rdx, 32                                             ; move the upper half to its place
  or        rax, rdx                                            ; put both halves together
  mov       r8, rax                                             ; keep the start
  xor       r9d, r9d                                            ; begin at place 0
  mov       ecx, READS                                          ; load the number of reads
.Measure_Next:
  mov       eax, [rbx+r9]                                       ; read four bytes, they are 0
  add       r9d, eax                                            ; use the number
  add       r9d, r12d                                           ; go to the next place
  and       r9d, r13d                                           ; stay inside
  dec       ecx                                                 ; count down
  jnz       .Measure_Next                                       ; repeat for all reads
.Measure_Stop:
  rdtsc                                                         ; read the clock again
  shl       rdx, 32                                             ; move the upper half to its place
  or        rax, rdx                                            ; put both halves together
  sub       rax, r8                                             ; calculate the time
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, READS                                          ; load the number of reads
  div       rcx                                                 ; calculate the time of one read
  ret                                                           ; return to caller

;
; @brief   Tests near and far memory.
;
; @details The memory is written once, so that Windows really gives it to us.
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
  mov       ecx, ROOM                                           ; load the number of bytes
  call      malloc                                              ; get them
  mov       rbx, rax                                            ; keep the address
  mov       rcx, rax                                            ; load the address
  xor       edx, edx                                            ; load 0
  mov       r8d, ROOM                                           ; load the number of bytes
  call      memset                                              ; write 0 everywhere
.main_Near:
  mov       r12d, NEAR_STEP                                     ; load the short way
  mov       r13d, NEAR_MASK                                     ; load the small room
  call      Measure                                             ; measure it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Word_Near]                                    ; load address of the name
  mov       r8d, eax                                            ; load the ticks
  call      printf                                              ; show them
.main_Far:
  mov       r12d, FAR_STEP                                      ; load the long way
  mov       r13d, FAR_MASK                                      ; load the large room
  call      Measure                                             ; measure it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Word_Far]                                     ; load address of the name
  mov       r8d, eax                                            ; load the ticks
  call      printf                                              ; show them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                        | **What it does**                                             |
| -------- | ----------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern malloc`                                 | `malloc` is not in this file. The linker finds it in a library. |
| 15       | `extern memset`                                 | `memset` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                                 | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `ROOM equ 0x10000000`                           | It gives a number a name: `ROOM` means `0x10000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 21       | `NEAR_MASK equ 0x3FFF`                          | It gives a number a name: `NEAR_MASK` means `0x3FFF` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `FAR_MASK equ ROOM-1`                           | It gives a number a name: `FAR_MASK` means `ROOM-1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 23       | `NEAR_STEP equ 64`                              | It gives a number a name: `NEAR_STEP` means `64` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `FAR_STEP equ 262336`                           | It gives a number a name: `FAR_STEP` means `262336` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `READS equ 4000000`                             | It gives a number a name: `READS` means `4000000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 31       | `section .data`                                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 32       | `Text:`                                         | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 33       | `db "%s memory: %d ticks for each read", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `Word_Near:`                                    | A name for the memory that follows. In the code, `Word_Near` is the address of its first byte, and `[Word_Near]` is what lies there. |
| 35       | `db "near", 0`                                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `Word_Far:`                                     | A name for the memory that follows. In the code, `Word_Far` is the address of its first byte, and `[Word_Far]` is what lies there. |
| 37       | `db "far ", 0`                                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 43       | `section .text`                                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `Measure:`                                      | The function `Measure` begins here. What it does: Measures the time of many reads. |
| 56       | `.Measure_Start:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Measure_Start`. |
| 57       | `rdtsc`                                         | It reads the clock of the processor, a number that counts very fast. The lower half goes into `eax`, the upper half into `edx`. |
| 58       | `shl rdx, 32`                                   | It moves all bits of `rdx` 32 places to the left. Zeros come in at the right. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 59       | `or rax, rdx`                                   | It sets every bit of `rax` to 1 where the number in `rdx` has a 1, and leaves the others alone. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 60       | `mov r8, rax`                                   | It copies the number in `rax` into `r8`. `rax` keeps its number, the old number in `r8` is gone. No flag changes. |
| 61       | `xor r9d, r9d`                                  | It compares `r9d` with itself, bit by bit. Equal bits give 0, so `r9d` becomes 0. This is the short way to write 0 into a register. Writing to `r9d` sets the upper half of `r9` to 0. ZF becomes 1. |
| 62       | `mov ecx, READS`                                | It puts the number `READS` (that is 4000000) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 63       | `.Measure_Next:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Measure_Next`. |
| 64       | `mov eax, [rbx+r9]`                             | It goes to the memory at the address in `rbx` plus `r9`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 65       | `add r9d, eax`                                  | It adds the number in `eax` to `r9d` (4 bytes). The sum stays in `r9d`. Writing to `r9d` sets the upper half of `r9` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 66       | `add r9d, r12d`                                 | It adds the number in `r12d` to `r9d` (4 bytes). The sum stays in `r9d`. Writing to `r9d` sets the upper half of `r9` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 67       | `and r9d, r13d`                                 | It keeps the bits of `r9d` where the number in `r13d` also has a 1, and sets all others to 0. Writing to `r9d` sets the upper half of `r9` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 68       | `dec ecx`                                       | It subtracts 1 from `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 69       | `jnz .Measure_Next`                             | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Measure_Next`. If no, it simply goes on with the next line. |
| 70       | `.Measure_Stop:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Measure_Stop`. |
| 71       | `rdtsc`                                         | It reads the clock of the processor, a number that counts very fast. The lower half goes into `eax`, the upper half into `edx`. |
| 72       | `shl rdx, 32`                                   | It moves all bits of `rdx` 32 places to the left. Zeros come in at the right. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 73       | `or rax, rdx`                                   | It sets every bit of `rax` to 1 where the number in `rdx` has a 1, and leaves the others alone. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 74       | `sub rax, r8`                                   | It subtracts the number in `r8` from `rax` (8 bytes). The difference stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 75       | `xor edx, edx`                                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 76       | `mov ecx, READS`                                | It puts the number `READS` (that is 4000000) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 77       | `div rcx`                                       | It divides the number in `rdx` and `rax` together by the number in `rcx`. The quotient goes into `rax`, and what is left over goes into `rdx`. The flags mean nothing afterwards. |
| 78       | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 88       | `main:`                                         | The function `main` begins here. What it does: Tests near and far memory. |
| 89       | `.main_Push_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 90       | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 91       | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 92       | `push r13`                                      | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 93       | `sub rsp, 32`                                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 94       | `mov ecx, ROOM`                                 | It puts the number `ROOM` (that is 0x10000000) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 95       | `call malloc`                                   | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gets memory from the heap. |
| 96       | `mov rbx, rax`                                  | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 97       | `mov rcx, rax`                                  | It copies the number in `rax` into `rcx`. `rax` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 98       | `xor edx, edx`                                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 99       | `mov r8d, ROOM`                                 | It puts the number `ROOM` (that is 0x10000000) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 100      | `call memset`                                   | It calls the function `memset`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `memset`. When `memset` is done, its `ret` comes back to the next line. What `memset` does: fills memory with one byte. |
| 101      | `.main_Near:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Near`. |
| 102      | `mov r12d, NEAR_STEP`                           | It puts the number `NEAR_STEP` (that is 64) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 103      | `mov r13d, NEAR_MASK`                           | It puts the number `NEAR_MASK` (that is 0x3FFF) into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 104      | `call Measure`                                  | It calls the function `Measure`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Measure`. When `Measure` is done, its `ret` comes back to the next line. What `Measure` does: Measures the time of many reads. |
| 105      | `lea rcx, [Text]`                               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 106      | `lea rdx, [Word_Near]`                          | It works out the address of `Word_Near` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 107      | `mov r8d, eax`                                  | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 108      | `call printf`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 109      | `.main_Far:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Far`. |
| 110      | `mov r12d, FAR_STEP`                            | It puts the number `FAR_STEP` (that is 262336) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 111      | `mov r13d, FAR_MASK`                            | It puts the number `FAR_MASK` (that is ROOM-1) into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 112      | `call Measure`                                  | It calls the function `Measure`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Measure`. When `Measure` is done, its `ret` comes back to the next line. What `Measure` does: Measures the time of many reads. |
| 113      | `lea rcx, [Text]`                               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 114      | `lea rdx, [Word_Far]`                           | It works out the address of `Word_Far` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 115      | `mov r8d, eax`                                  | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 116      | `call printf`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 117      | `.main_Pop_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 118      | `xor eax, eax`                                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 119      | `add rsp, 32`                                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 120      | `pop r13`                                       | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 121      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 122      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 123      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `speed` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK012
PS> nasm -f win64 speed.asm
PS> gcc speed.obj -o speed.exe
PS> gdb -q .\speed.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7a5e5148c in main ()
(gdb) x/i $rip
=> 0x7ff7a5e5148c <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 12 speed
```

#### Step 1 of 63, line 90: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5148c <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a5e57170     140701616927088        r8  0x79b970           7977328              * rip    0x7ff7a5e5148d     <main+1>
  rbx 0x7ff7a5e57040     140701616926784        r9  0x79b478           7976056                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x742eedf21ce8     127744909384936        cs     0x33               51
  rdx 0x798840           7964736                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a5e51510
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7a5e57040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7a5e5148c` and is now `0x7ff7a5e5148d`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 e5 a5 f7 7f 00 00`. As a number that is `0x7ff7a5e57040`.

#### Step 2 of 63, line 91: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5148d <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a5e57170     140701616927088        r8  0x79b970           7977328              * rip    0x7ff7a5e5148f     <main+3>
  rbx 0x7ff7a5e57040     140701616926784        r9  0x79b478           7976056                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x742eedf21ce8     127744909384936        cs     0x33               51
  rdx 0x798840           7964736                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
0x5ffe88:    0x00007ff7a5e510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a5e51510    0x00000000005ffedc
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7a5e5148d` and is now `0x7ff7a5e5148f`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 63, line 92: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5148f <main+3>:    push   r13
(gdb) stepi
[New Thread 26448.0x5690]
(gdb) info registers
  rax 0x7ff7a5e57170     140701616927088        r8  0x79b970           7977328              * rip    0x7ff7a5e51491     <main+5>
  rbx 0x7ff7a5e57040     140701616926784        r9  0x79b478           7976056                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x742eedf21ce8     127744909384936        cs     0x33               51
  rdx 0x798840           7964736                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a5e51510
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 7964736 (in hex `0x798840`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff7a5e5148f` and is now `0x7ff7a5e51491`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `40 88 79 00 00 00 00 00`. As a number that is 7964736 (in hex `0x798840`).

#### Step 4 of 63, line 93: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51491 <main+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a5e57170     140701616927088        r8  0x79b970           7977328              * rip    0x7ff7a5e51495     <main+9>
  rbx 0x7ff7a5e57040     140701616926784        r9  0x79b478           7976056                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x742eedf21ce8     127744909384936        cs     0x33               51
  rdx 0x798840           7964736                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `rsp` held 6291056 (in hex `0x5ffe70`). The processor calculates 6291056 − 32 = 6291024 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe50`. `rip` was `0x7ff7a5e51491` and is now `0x7ff7a5e51495`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 63, line 94: `mov ecx, ROOM`

*load the number of bytes*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51495 <main+9>:    mov    ecx,0x10000000
(gdb) stepi
(gdb) info registers
  rax 0x7ff7a5e57170     140701616927088        r8  0x79b970           7977328              * rip    0x7ff7a5e5149a     <main+14>
  rbx 0x7ff7a5e57040     140701616926784        r9  0x79b478           7976056                eflags 0x206              [ PF IF ]
* rcx 0x10000000         268435456              r10 0x742eedf21ce8     127744909384936        cs     0x33               51
  rdx 0x798840           7964736                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 268435456 (in hex `0x10000000`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x10000000`. `rip` was `0x7ff7a5e51495` and is now `0x7ff7a5e5149a`. The instruction is 5 bytes long (`b9 00 00 00 10`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 63, line 95: `call malloc`

*get them*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5149a <main+14>:    call   0x7ff7a5e528b8 <malloc>
(gdb) nexti
(gdb) info registers
* rax 0xa9a040           11116608             * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e5149f     <main+19>
  rbx 0x7ff7a5e57040     140701616926784      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x790000           7929856              * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It calls a function that we did not write: `malloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11116608 (in hex `0xa9a040`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7a5e57170` and is now `0xa9a040`. `rcx` was `0x10000000` and is now `0x790000`. `rdx` was `0x798840` and is now `0x10000`. `r8` was `0x79b970` and is now `0x7ffffffffffffffc`. `r9` was `0x79b478` and is now `0x0`. `r10` was `0x742eedf21ce8` and is now `0x0`. `r11` was `0x5ffe88` and is now `0x246`. `rip` was `0x7ff7a5e5149a` and is now `0x7ff7a5e5149f`. The instruction is 5 bytes long (`e8 19 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 63, line 96: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5149f <main+19>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0xa9a040           11116608               r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e514a2     <main+22>
* rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x790000           7929856                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 11116608 (in hex `0xa9a040`). Before, `rbx` held `0x7ff7a5e57040`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff7a5e57040` and is now `0xa9a040`. `rip` was `0x7ff7a5e5149f` and is now `0x7ff7a5e514a2`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 63, line 97: `mov rcx, rax`

*load the address*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514a2 <main+22>:    mov    rcx,rax
(gdb) stepi
(gdb) info registers
  rax 0xa9a040           11116608               r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e514a5     <main+25>
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xa9a040           11116608               r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It copies 8 bytes from `rax` into `rcx`. The number is 11116608 (in hex `0xa9a040`). Before, `rcx` held `0x790000`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x790000` and is now `0xa9a040`. `rip` was `0x7ff7a5e514a2` and is now `0x7ff7a5e514a5`. The instruction is 3 bytes long (`48 89 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 63, line 98: `xor edx, edx`

*load 0*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514a5 <main+25>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0xa9a040           11116608               r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e514a7     <main+27>
  rbx 0xa9a040           11116608               r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0xa9a040           11116608               r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 65536 (in hex `0x10000`).
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7a5e514a5` and is now `0x7ff7a5e514a7`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 63, line 99: `mov r8d, ROOM`

*load the number of bytes*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514a7 <main+27>:    mov    r8d,0x10000000
(gdb) stepi
(gdb) info registers
  rax 0xa9a040           11116608             * r8  0x10000000         268435456            * rip    0x7ff7a5e514ad     <main+33>
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0xa9a040           11116608               r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 268435456 (in hex `0x10000000`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x10000000`. `rip` was `0x7ff7a5e514a7` and is now `0x7ff7a5e514ad`. The instruction is 6 bytes long (`41 b8 00 00 00 10`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 63, line 100: `call memset`

*write 0 everywhere*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514ad <main+33>:    call   0x7ff7a5e527c0 <memset>
(gdb) nexti
(gdb) info registers
  rax 0xa9a040           11116608               r8  0x10000000         268435456            * rip    0x7ff7a5e514b2     <main.main_Near>
  rbx 0xa9a040           11116608             * r9  0xa9a040           11116608             * eflags 0x202              [ IF ]
* rcx 0x0                0                    * r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x0                0                    * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It calls a function that we did not write: `memset`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11116608 (in hex `0xa9a040`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xa9a040` and is now `0x0`. `r9` was `0x0` and is now `0xa9a040`. `r10` was `0x0` and is now `0x7ffd15eb0000`. `r11` was `0x246` and is now `0x0`. `rip` was `0x7ff7a5e514ad` and is now `0x7ff7a5e514b2`. The instruction is 5 bytes long (`e8 0e 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 63, line 102: `mov r12d, NEAR_STEP`

*load the short way*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514b2 <main.main_Near>:    mov    r12d,0x40
(gdb) stepi
(gdb) info registers
  rax 0xa9a040           11116608               r8  0x10000000         268435456            * rip    0x7ff7a5e514b8     <main.main_Near+6>
  rbx 0xa9a040           11116608               r9  0xa9a040           11116608               eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 64 (in hex `0x40`) into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x40`. `rip` was `0x7ff7a5e514b2` and is now `0x7ff7a5e514b8`. The instruction is 6 bytes long (`41 bc 40 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 63, line 103: `mov r13d, NEAR_MASK`

*load the small room*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514b8 <main.main_Near+6>:    mov    r13d,0x3fff
(gdb) stepi
(gdb) info registers
  rax 0xa9a040           11116608               r8  0x10000000         268435456            * rip    0x7ff7a5e514be     <main.main_Near+12>
  rbx 0xa9a040           11116608               r9  0xa9a040           11116608               eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                   * r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 16383 (in hex `0x3fff`) into `r13d`. That fills 4 bytes. Before, `r13d` held `0x798840`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x798840` and is now `0x3fff`. `rip` was `0x7ff7a5e514b8` and is now `0x7ff7a5e514be`. The instruction is 6 bytes long (`41 bd ff 3f 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 63, line 104: `call Measure`

*measure it*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514be <main.main_Near+12>:    call   0x7ff7a5e51450 <Measure.Measure_Start>
(gdb) stepi
(gdb) info registers
  rax 0xa9a040           11116608               r8  0x10000000         268435456            * rip    0x7ff7a5e51450     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0xa9a040           11116608               eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7a5e514c3`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Measure`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7a5e514be` and is now `0x7ff7a5e51450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `c3 14 e5 a5 f7 7f 00 00`. As a number that is `0x7ff7a5e514c3`.

#### Step 15 of 63, line 57: `rdtsc`

*read the clock into edx and eax*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51450 <Measure.Measure_Start>:    rdtsc
(gdb) stepi
(gdb) info registers
* rax 0x77c4c932         2009385266             r8  0x10000000         268435456            * rip    0x7ff7a5e51452     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0xa9a040           11116608               eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x1a628            108072                 r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It reads the clock of the processor. The lower half of the count goes into `eax`, the upper half into `edx`. The count is different every time.
- **Registers:**  `rax` was `0xa9a040` and is now `0x77c4c932`. `rdx` was `0x0` and is now `0x1a628`. `rip` was `0x7ff7a5e51450` and is now `0x7ff7a5e51452`. The instruction is 2 bytes long (`0f 31`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 63, line 58: `shl rdx, 32`

*move the upper half to its place*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51452 <Measure.Measure_Start+2>:    shl    rdx,0x20
(gdb) stepi
(gdb) info registers
  rax 0x77c4c932         2009385266             r8  0x10000000         268435456            * rip    0x7ff7a5e51456     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0xa9a040           11116608             * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It moves all bits of `rdx` 32 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0001 1010 0110 0010 1000 before = 1080720000 0000 0000 0001 1010 0110 0010 1000 0000 0000 0000 0000 0000 0000 0000 0000 after = 0x1a62800000000`
- **Registers:**  `rdx` was `0x1a628` and is now `0x1a62800000000`. `rip` was `0x7ff7a5e51452` and is now `0x7ff7a5e51456`. The instruction is 4 bytes long (`48 c1 e2 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 63, line 59: `or rax, rdx`

*put both halves together*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51456 <Measure.Measure_Start+6>:    or     rax,rdx
(gdb) stepi
(gdb) info registers
* rax 0x1a62877c4c932    464167714998578        r8  0x10000000         268435456            * rip    0x7ff7a5e51459     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0xa9a040           11116608             * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 0111 0111 1100 0100 1100 1001 0011 0010 first0000 0000 0000 0001 1010 0110 0010 1000 0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0001 1010 0110 0010 1000 0111 0111 1100 0100 1100 1001 0011 0010 result = 0x1a62877c4c932`
- **Registers:**  `rax` was `0x77c4c932` and is now `0x1a62877c4c932`. `rip` was `0x7ff7a5e51456` and is now `0x7ff7a5e51459`. The instruction is 3 bytes long (`48 09 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 63, line 60: `mov r8, rax`

*keep the start*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51459 <Measure.Measure_Start+9>:    mov    r8,rax
(gdb) stepi
(gdb) info registers
  rax 0x1a62877c4c932    464167714998578      * r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e5145c     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0xa9a040           11116608               eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It copies 8 bytes from `rax` into `r8`. The number is `0x1a62877c4c932`. Before, `r8` held `0x10000000`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x10000000` and is now `0x1a62877c4c932`. `rip` was `0x7ff7a5e51459` and is now `0x7ff7a5e5145c`. The instruction is 3 bytes long (`49 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 63, line 61: `xor r9d, r9d`

*begin at place 0*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5145c <Measure.Measure_Start+12>:    xor    r9d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x1a62877c4c932    464167714998578        r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e5145f     <Measure.Measure_St…
  rbx 0xa9a040           11116608             * r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r9d`. Before, it held 11116608 (in hex `0xa9a040`).
- **Registers:**  `r9` was `0xa9a040` and is now `0x0`. `rip` was `0x7ff7a5e5145c` and is now `0x7ff7a5e5145f`. The instruction is 3 bytes long (`45 31 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 63, line 62: `mov ecx, READS`

*load the number of reads*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5145f <Measure.Measure_Start+15>:    mov    ecx,0x3d0900
(gdb) stepi
(gdb) info registers
  rax 0x1a62877c4c932    464167714998578        r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51464     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
* rcx 0x3d0900           4000000                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 4000000 (in hex `0x3d0900`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x3d0900`. `rip` was `0x7ff7a5e5145f` and is now `0x7ff7a5e51464`. The instruction is 5 bytes long (`b9 00 09 3d 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 63, line 64: `mov eax, [rbx+r9]`

*read four bytes, they are 0*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51464 <Measure.Measure_Next>:    mov    eax,DWORD PTR [rbx+r9*1]
(gdb) x/4xb 0xa9a040
0xa9a040:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51468     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x3d0900           4000000                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/4xb 0xa9a040
0xa9a040:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 11116608 (in hex `0xa9a040`) and `r9` holds `0`. It calculates `rbx+r9` and gets `0xa9a040`. It copies 4 bytes from the memory at `[rbx+r9]` into `eax`. The number is `0`. Before, `eax` held `0x77c4c932`. That old number is gone now. The memory at `[rbx+r9]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1a62877c4c932` and is now `0x0`. `rip` was `0x7ff7a5e51464` and is now `0x7ff7a5e51468`. The instruction is 4 bytes long (`42 8b 04 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9a040`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 22 of 63, line 65: `add r9d, eax`

*use the number*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51468 <Measure.Measure_Next+4>:    add    r9d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e5146b     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x3d0900           4000000                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `r9d` held `0`. `eax` holds `0`. The processor calculates 0 + 0 = 0 and puts the result into `r9d`.
- **Registers:**  `rip` was `0x7ff7a5e51468` and is now `0x7ff7a5e5146b`. The instruction is 3 bytes long (`41 01 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 63, line 66: `add r9d, r12d`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5146b <Measure.Measure_Next+7>:    add    r9d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e5146e     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608             * r9  0x40               64                   * eflags 0x202              [ IF ]
  rcx 0x3d0900           4000000                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `r9d` held `0`. `r12d` holds 64 (in hex `0x40`). The processor calculates 0 + 64 = 64 and puts the result into `r9d`.
- **Registers:**  `r9` was `0x0` and is now `0x40`. `rip` was `0x7ff7a5e5146b` and is now `0x7ff7a5e5146e`. The instruction is 3 bytes long (`45 01 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 63, line 67: `and r9d, r13d`

*stay inside*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5146e <Measure.Measure_Next+10>:    and    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51471     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608               r9  0x40               64                     eflags 0x202              [ IF ]
  rcx 0x3d0900           4000000                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0100 0000 first0000 0000 0000 0000 0011 1111 1111 1111 second0000 0000 0000 0000 0000 0000 0100 0000 result = 64`
- **Registers:**  `rip` was `0x7ff7a5e5146e` and is now `0x7ff7a5e51471`. The instruction is 3 bytes long (`45 21 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 63, line 68: `dec ecx`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51471 <Measure.Measure_Next+13>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51473     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608               r9  0x40               64                   * eflags 0x216              [ PF AF IF ]
* rcx 0x3d08ff           3999999                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `ecx` held 4000000 (in hex `0x3d0900`). `dec` subtracts 1, and now it holds 3999999 (in hex `0x3d08ff`).
- **Registers:**  `rcx` was `0x3d0900` and is now `0x3d08ff`. `rip` was `0x7ff7a5e51471` and is now `0x7ff7a5e51473`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 63, line 69: `jnz .Measure_Next`

*repeat for all reads*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51473 <Measure.Measure_Next+15>:    jne    0x7ff7a5e51464 <Measure.Measure_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51464     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608               r9  0x40               64                     eflags 0x216              [ PF AF IF ]
  rcx 0x3d08ff           3999999                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Measure_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7a5e51473` and is now `0x7ff7a5e51464`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 63, line 64: `mov eax, [rbx+r9]`

*read four bytes, they are 0*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51464 <Measure.Measure_Next>:    mov    eax,DWORD PTR [rbx+r9*1]
(gdb) x/4xb 0xa9a080
0xa9a080:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51468     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608               r9  0x40               64                     eflags 0x216              [ PF AF IF ]
  rcx 0x3d08ff           3999999                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/4xb 0xa9a080
0xa9a080:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** First the processor works out the address. `rbx` holds 11116608 (in hex `0xa9a040`) and `r9` holds 64 (in hex `0x40`). It calculates `rbx+r9` and gets `0xa9a080`. It copies 4 bytes from the memory at `[rbx+r9]` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+r9]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7a5e51464` and is now `0x7ff7a5e51468`. The instruction is 4 bytes long (`42 8b 04 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9a080`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 28 of 63, line 65: `add r9d, eax`

*use the number*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51468 <Measure.Measure_Next+4>:    add    r9d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e5146b     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608               r9  0x40               64                   * eflags 0x202              [ IF ]
  rcx 0x3d08ff           3999999                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `r9d` held 64 (in hex `0x40`). `eax` holds `0`. The processor calculates 64 + 0 = 64 and puts the result into `r9d`.
- **Registers:**  `rip` was `0x7ff7a5e51468` and is now `0x7ff7a5e5146b`. The instruction is 3 bytes long (`41 01 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 63, line 66: `add r9d, r12d`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5146b <Measure.Measure_Next+7>:    add    r9d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e5146e     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608             * r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x3d08ff           3999999                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `r9d` held 64 (in hex `0x40`). `r12d` holds 64 (in hex `0x40`). The processor calculates 64 + 64 = 128 and puts the result into `r9d`.
- **Registers:**  `r9` was `0x40` and is now `0x80`. `rip` was `0x7ff7a5e5146b` and is now `0x7ff7a5e5146e`. The instruction is 3 bytes long (`45 01 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 63, line 67: `and r9d, r13d`

*stay inside*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5146e <Measure.Measure_Next+10>:    and    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51471     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608               r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x3d08ff           3999999                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 1000 0000 first0000 0000 0000 0000 0011 1111 1111 1111 second0000 0000 0000 0000 0000 0000 1000 0000 result = 128`
- **Registers:**  `rip` was `0x7ff7a5e5146e` and is now `0x7ff7a5e51471`. The instruction is 3 bytes long (`45 21 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 63, line 68: `dec ecx`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51471 <Measure.Measure_Next+13>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51473     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608               r9  0x80               128                    eflags 0x202              [ IF ]
* rcx 0x3d08fe           3999998                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `ecx` held 3999999 (in hex `0x3d08ff`). `dec` subtracts 1, and now it holds 3999998 (in hex `0x3d08fe`).
- **Registers:**  `rcx` was `0x3d08ff` and is now `0x3d08fe`. `rip` was `0x7ff7a5e51471` and is now `0x7ff7a5e51473`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 63, line 69: `jnz .Measure_Next`

*repeat for all reads*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51473 <Measure.Measure_Next+15>:    jne    0x7ff7a5e51464 <Measure.Measure_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51464     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608               r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x3d08fe           3999998                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62800000000    464165705613312        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Measure_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7a5e51473` and is now `0x7ff7a5e51464`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-23
(gdb) continue
```

#### Step 33 of 63, line 71: `rdtsc`

*read the clock again*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51475 <Measure.Measure_Stop>:    rdtsc
(gdb) stepi
(gdb) info registers
* rax 0xf95f794          261486484              r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51477     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x1a62a            108074                 r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It reads the clock of the processor. The lower half of the count goes into `eax`, the upper half into `edx`. The count is different every time.
- **Registers:**  `rax` was `0x0` and is now `0xf95f794`. `rdx` was `0x1a62800000000` and is now `0x1a62a`. `rip` was `0x7ff7a5e51475` and is now `0x7ff7a5e51477`. The instruction is 2 bytes long (`0f 31`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 63, line 72: `shl rdx, 32`

*move the upper half to its place*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51477 <Measure.Measure_Stop+2>:    shl    rdx,0x20
(gdb) stepi
(gdb) info registers
  rax 0xf95f794          261486484              r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e5147b     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x1a62a00000000    464174295547904        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It moves all bits of `rdx` 32 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0001 1010 0110 0010 1010 before = 1080740000 0000 0000 0001 1010 0110 0010 1010 0000 0000 0000 0000 0000 0000 0000 0000 after = 0x1a62a00000000`
- **Registers:**  `rdx` was `0x1a62a` and is now `0x1a62a00000000`. `rip` was `0x7ff7a5e51477` and is now `0x7ff7a5e5147b`. The instruction is 4 bytes long (`48 c1 e2 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 63, line 73: `or rax, rdx`

*put both halves together*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5147b <Measure.Measure_Stop+6>:    or     rax,rdx
(gdb) stepi
(gdb) info registers
* rax 0x1a62a0f95f794    464174557034388        r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e5147e     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62a00000000    464174295547904        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 0000 1111 1001 0101 1111 0111 1001 0100 first0000 0000 0000 0001 1010 0110 0010 1010 0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0001 1010 0110 0010 1010 0000 1111 1001 0101 1111 0111 1001 0100 result = 0x1a62a0f95f794`
- **Registers:**  `rax` was `0xf95f794` and is now `0x1a62a0f95f794`. `rip` was `0x7ff7a5e5147b` and is now `0x7ff7a5e5147e`. The instruction is 3 bytes long (`48 09 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 63, line 74: `sub rax, r8`

*calculate the time*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5147e <Measure.Measure_Stop+9>:    sub    rax,r8
(gdb) stepi
(gdb) info registers
* rax 0x197d12e62        6842035810             r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51481     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1a62a00000000    464174295547904        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `rax` held `0x1a62a0f95f794`. `r8` holds `0x1a62877c4c932`. The processor calculates 0x1a62a0f95f794 − 0x1a62877c4c932 = 0x197d12e62 and puts the result into `rax`.
- **Registers:**  `rax` was `0x1a62a0f95f794` and is now `0x197d12e62`. `rip` was `0x7ff7a5e5147e` and is now `0x7ff7a5e51481`. The instruction is 3 bytes long (`4c 29 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 63, line 75: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51481 <Measure.Measure_Stop+12>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x197d12e62        6842035810             r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51483     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rdx` was `0x1a62a00000000` and is now `0x0`. `rip` was `0x7ff7a5e51481` and is now `0x7ff7a5e51483`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 63, line 76: `mov ecx, READS`

*load the number of reads*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51483 <Measure.Measure_Stop+14>:    mov    ecx,0x3d0900
(gdb) stepi
(gdb) info registers
  rax 0x197d12e62        6842035810             r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e51488     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
* rcx 0x3d0900           4000000                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 4000000 (in hex `0x3d0900`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x3d0900`. `rip` was `0x7ff7a5e51483` and is now `0x7ff7a5e51488`. The instruction is 5 bytes long (`b9 00 09 3d 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 63, line 77: `div rcx`

*calculate the time of one read*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51488 <Measure.Measure_Stop+19>:    div    rcx
(gdb) stepi
(gdb) info registers
* rax 0x6ae              1710                   r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e5148b     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x3d0900           4000000                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x1f1062           2035810                r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514c3    0x00007ff7a5e57040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** The number to divide stands in `rdx` and `rax` together. That is 6842035810. It is divided by `rcx`, which is 4000000. Division gives two results: 6842035810 : 4000000 = 1710, remainder 2035810. The result goes into `rax` and the remainder into `rdx`.
- **Registers:**  `rax` was `0x197d12e62` and is now `0x6ae`. `rdx` was `0x0` and is now `0x1f1062`. `rip` was `0x7ff7a5e51488` and is now `0x7ff7a5e5148b`. The instruction is 3 bytes long (`48 f7 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 63, line 78: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5148b <Measure.Measure_Stop+22>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x6ae              1710                   r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e514c3     <main.main_Near+17>
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x3d0900           4000000                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1f1062           2035810                r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7a5e514c3`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7a5e5148b` and is now `0x7ff7a5e514c3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `c3 14 e5 a5 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 41 of 63, line 105: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514c3 <main.main_Near+17>:    lea    rcx,[rip+0x1b36]        # 0x7ff7a5e53000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x6ae              1710                   r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e514ca     <main.main_Near+24>
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7a5e53000     140701616910336        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x1f1062           2035810                r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a5e53000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x3d0900` and is now `0x7ff7a5e53000`. `rip` was `0x7ff7a5e514c3` and is now `0x7ff7a5e514ca`. The instruction is 7 bytes long (`48 8d 0d 36 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 63, line 106: `lea rdx, [Word_Near]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514ca <main.main_Near+24>:    lea    rdx,[rip+0x1b52]        # 0x7ff7a5e53023 <Word_Near>
(gdb) stepi
(gdb) info registers
  rax 0x6ae              1710                   r8  0x1a62877c4c932    464167714998578      * rip    0x7ff7a5e514d1     <main.main_Near+31>
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7a5e53000     140701616910336        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x7ff7a5e53023     140701616910371        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a5e53023` goes into `rdx`. This is the address of `Word_Near`.
- **Registers:**  `rdx` was `0x1f1062` and is now `0x7ff7a5e53023`. `rip` was `0x7ff7a5e514ca` and is now `0x7ff7a5e514d1`. The instruction is 7 bytes long (`48 8d 15 52 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 63, line 107: `mov r8d, eax`

*load the ticks*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514d1 <main.main_Near+31>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x6ae              1710                 * r8  0x6ae              1710                 * rip    0x7ff7a5e514d4     <main.main_Near+34>
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7a5e53000     140701616910336        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x7ff7a5e53023     140701616910371        r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 1710 (in hex `0x6ae`). Before, `r8d` held `0x77c4c932`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1a62877c4c932` and is now `0x6ae`. `rip` was `0x7ff7a5e514d1` and is now `0x7ff7a5e514d4`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 63, line 108: `call printf`

*show them*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514d4 <main.main_Near+34>:    call   0x7ff7a5e52660 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x26               38                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e514d9     <main.main_Far>
  rbx 0xa9a040           11116608             * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x40               64                     ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x00007ff7a5e53023
0x5ffe60:    0x00000000000006ae    0x0000000000000000
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 38 (in hex `0x26`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x6ae` and is now `0x26`. `rcx` was `0x7ff7a5e53000` and is now `0x5ffda0`. `rdx` was `0x7ff7a5e53023` and is now `0x10000`. `r8` was `0x6ae` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x7ffd15eb0000` and is now `0x5ffa6c`. `r11` was `0x0` and is now `0x5ffca0`. `rip` was `0x7ff7a5e514d4` and is now `0x7ff7a5e514d9`. The instruction is 5 bytes long (`e8 87 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 63, line 110: `mov r12d, FAR_STEP`

*load the long way*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514d9 <main.main_Far>:    mov    r12d,0x400c0
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e514df     <main.main_Far+6>
  rbx 0xa9a040           11116608               r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0x3fff             16383                  es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x00007ff7a5e53023
0x5ffe60:    0x00000000000006ae    0x0000000000000000
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 262336 (in hex `0x400c0`) into `r12d`. That fills 4 bytes. Before, `r12d` held 64 (in hex `0x40`). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x40` and is now `0x400c0`. `rip` was `0x7ff7a5e514d9` and is now `0x7ff7a5e514df`. The instruction is 6 bytes long (`41 bc c0 00 04 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 63, line 111: `mov r13d, FAR_MASK`

*load the large room*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514df <main.main_Far+6>:    mov    r13d,0xfffffff
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e514e5     <main.main_Far+12>
  rbx 0xa9a040           11116608               r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                   * r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x00007ff7a5e53023
0x5ffe60:    0x00000000000006ae    0x0000000000000000
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 268435455 (in hex `0xfffffff`) into `r13d`. That fills 4 bytes. Before, `r13d` held 16383 (in hex `0x3fff`). That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x3fff` and is now `0xfffffff`. `rip` was `0x7ff7a5e514df` and is now `0x7ff7a5e514e5`. The instruction is 6 bytes long (`41 bd ff ff ff 0f`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 63, line 112: `call Measure`

*measure it*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514e5 <main.main_Far+12>:    call   0x7ff7a5e51450 <Measure.Measure_Start>
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e51450     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514ea    0x00007ff7a5e57040
0x5ffe58:    0x00007ff7a5e53023    0x00000000000006ae
0x5ffe68:    0x0000000000000000    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7a5e514ea`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Measure`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7a5e514e5` and is now `0x7ff7a5e51450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `ea 14 e5 a5 f7 7f 00 00`. As a number that is `0x7ff7a5e514ea`.

#### Step 48 of 63, line 57: `rdtsc`

*read the clock into edx and eax*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51450 <Measure.Measure_Start>:    rdtsc
(gdb) stepi
(gdb) info registers
* rax 0x16eda9b8         384674232              r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e51452     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x1a62a            108074                 r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514ea    0x00007ff7a5e57040
0x5ffe58:    0x00007ff7a5e53023    0x00000000000006ae
0x5ffe68:    0x0000000000000000    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It reads the clock of the processor. The lower half of the count goes into `eax`, the upper half into `edx`. The count is different every time.
- **Registers:**  `rax` was `0x26` and is now `0x16eda9b8`. `rdx` was `0x10000` and is now `0x1a62a`. `rip` was `0x7ff7a5e51450` and is now `0x7ff7a5e51452`. The instruction is 2 bytes long (`0f 31`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes in this step. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 63, line 58: `shl rdx, 32`

*move the upper half to its place*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51452 <Measure.Measure_Start+2>:    shl    rdx,0x20
(gdb) stepi
(gdb) info registers
  rax 0x16eda9b8         384674232              r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e51456     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x1a62a00000000    464174295547904        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514ea    0x00007ff7a5e57040
0x5ffe58:    0x00007ff7a5e53023    0x00000000000006ae
0x5ffe68:    0x0000000000000000    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It moves all bits of `rdx` 32 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0001 1010 0110 0010 1010 before = 1080740000 0000 0000 0001 1010 0110 0010 1010 0000 0000 0000 0000 0000 0000 0000 0000 after = 0x1a62a00000000`
- **Registers:**  `rdx` was `0x1a62a` and is now `0x1a62a00000000`. `rip` was `0x7ff7a5e51452` and is now `0x7ff7a5e51456`. The instruction is 4 bytes long (`48 c1 e2 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 63, line 59: `or rax, rdx`

*put both halves together*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51456 <Measure.Measure_Start+6>:    or     rax,rdx
(gdb) stepi
(gdb) info registers
* rax 0x1a62a16eda9b8    464174680222136        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e51459     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x1a62a00000000    464174295547904        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514ea    0x00007ff7a5e57040
0x5ffe58:    0x00007ff7a5e53023    0x00000000000006ae
0x5ffe68:    0x0000000000000000    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 0001 0110 1110 1101 1010 1001 1011 1000 first0000 0000 0000 0001 1010 0110 0010 1010 0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0001 1010 0110 0010 1010 0001 0110 1110 1101 1010 1001 1011 1000 result = 0x1a62a16eda9b8`
- **Registers:**  `rax` was `0x16eda9b8` and is now `0x1a62a16eda9b8`. `rip` was `0x7ff7a5e51456` and is now `0x7ff7a5e51459`. The instruction is 3 bytes long (`48 09 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 63, line 60: `mov r8, rax`

*keep the start*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51459 <Measure.Measure_Start+9>:    mov    r8,rax
(gdb) stepi
(gdb) info registers
  rax 0x1a62a16eda9b8    464174680222136      * r8  0x1a62a16eda9b8    464174680222136      * rip    0x7ff7a5e5145c     <Measure.Measure_St…
  rbx 0xa9a040           11116608               r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x1a62a00000000    464174295547904        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514ea    0x00007ff7a5e57040
0x5ffe58:    0x00007ff7a5e53023    0x00000000000006ae
0x5ffe68:    0x0000000000000000    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It copies 8 bytes from `rax` into `r8`. The number is `0x1a62a16eda9b8`. Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1a62a16eda9b8`. `rip` was `0x7ff7a5e51459` and is now `0x7ff7a5e5145c`. The instruction is 3 bytes long (`49 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 63, line 61: `xor r9d, r9d`

*begin at place 0*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5145c <Measure.Measure_Start+12>:    xor    r9d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x1a62a16eda9b8    464174680222136        r8  0x1a62a16eda9b8    464174680222136      * rip    0x7ff7a5e5145f     <Measure.Measure_St…
  rbx 0xa9a040           11116608             * r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x1a62a00000000    464174295547904        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514ea    0x00007ff7a5e57040
0x5ffe58:    0x00007ff7a5e53023    0x00000000000006ae
0x5ffe68:    0x0000000000000000    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r9d`. Before, it held 8258 (in hex `0x2042`).
- **Registers:**  `r9` was `0x2042` and is now `0x0`. `rip` was `0x7ff7a5e5145c` and is now `0x7ff7a5e5145f`. The instruction is 3 bytes long (`45 31 c9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 63, line 62: `mov ecx, READS`

*load the number of reads*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5145f <Measure.Measure_Start+15>:    mov    ecx,0x3d0900
(gdb) stepi
(gdb) info registers
  rax 0x1a62a16eda9b8    464174680222136        r8  0x1a62a16eda9b8    464174680222136      * rip    0x7ff7a5e51464     <Measure.Measure_Ne…
  rbx 0xa9a040           11116608               r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
* rcx 0x3d0900           4000000                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x1a62a00000000    464174295547904        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7a5e514ea    0x00007ff7a5e57040
0x5ffe58:    0x00007ff7a5e53023    0x00000000000006ae
0x5ffe68:    0x0000000000000000    0x0000000000798840
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It puts the number 4000000 (in hex `0x3d0900`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffda0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x3d0900`. `rip` was `0x7ff7a5e5145f` and is now `0x7ff7a5e51464`. The instruction is 5 bytes long (`b9 00 09 3d 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+94
(gdb) continue
```

#### Step 54 of 63, line 113: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514ea <main.main_Far+17>:    lea    rcx,[rip+0x1b0f]        # 0x7ff7a5e53000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x1bd              445                    r8  0x1a62a16eda9b8    464174680222136      * rip    0x7ff7a5e514f1     <main.main_Far+24>
  rbx 0xa9a040           11116608               r9  0x1c6c000          29802496               eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7a5e53000     140701616910336        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x37b50d           3650829                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x00007ff7a5e53023
0x5ffe60:    0x00000000000006ae    0x0000000000000000
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a5e53000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x3d0900` and is now `0x7ff7a5e53000`. `rip` was `0x7ff7a5e514ea` and is now `0x7ff7a5e514f1`. The instruction is 7 bytes long (`48 8d 0d 0f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 63, line 114: `lea rdx, [Word_Far]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514f1 <main.main_Far+24>:    lea    rdx,[rip+0x1b30]        # 0x7ff7a5e53028 <Word_Far>
(gdb) stepi
(gdb) info registers
  rax 0x1bd              445                    r8  0x1a62a16eda9b8    464174680222136      * rip    0x7ff7a5e514f8     <main.main_Far+31>
  rbx 0xa9a040           11116608               r9  0x1c6c000          29802496               eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7a5e53000     140701616910336        r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x7ff7a5e53028     140701616910376        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x00007ff7a5e53023
0x5ffe60:    0x00000000000006ae    0x0000000000000000
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7a5e53028` goes into `rdx`. This is the address of `Word_Far`.
- **Registers:**  `rdx` was `0x37b50d` and is now `0x7ff7a5e53028`. `rip` was `0x7ff7a5e514f1` and is now `0x7ff7a5e514f8`. The instruction is 7 bytes long (`48 8d 15 30 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 63, line 115: `mov r8d, eax`

*load the ticks*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514f8 <main.main_Far+31>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1bd              445                  * r8  0x1bd              445                  * rip    0x7ff7a5e514fb     <main.main_Far+34>
  rbx 0xa9a040           11116608               r9  0x1c6c000          29802496               eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7a5e53000     140701616910336        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x7ff7a5e53028     140701616910376        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x00007ff7a5e53023
0x5ffe60:    0x00000000000006ae    0x0000000000000000
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 445 (in hex `0x1bd`). Before, `r8d` held `0x16eda9b8`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1a62a16eda9b8` and is now `0x1bd`. `rip` was `0x7ff7a5e514f8` and is now `0x7ff7a5e514fb`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 63, line 116: `call printf`

*show them*

```text
(gdb) x/i $rip
=> 0x7ff7a5e514fb <main.main_Far+34>:    call   0x7ff7a5e52660 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x25               37                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e51500     <main.main_Pop_Regi…
  rbx 0xa9a040           11116608             * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x00007ff7a5e53028
0x5ffe60:    0x00000000000001bd    0x0000000001c6c000
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 37 (in hex `0x25`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1bd` and is now `0x25`. `rcx` was `0x7ff7a5e53000` and is now `0x5ffda0`. `rdx` was `0x7ff7a5e53028` and is now `0x10000`. `r8` was `0x1bd` and is now `0x7ffffffffffffffc`. `r9` was `0x1c6c000` and is now `0x2042`. `r10` was `0x5ffa6c` and is now `0x5ffa6d`. `rip` was `0x7ff7a5e514fb` and is now `0x7ff7a5e51500`. The instruction is 5 bytes long (`e8 60 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 63, line 118: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51500 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e51502     <main.main_Pop_Regi…
  rbx 0xa9a040           11116608               r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7a5e57040    0x00007ff7a5e53028
0x5ffe60:    0x00000000000001bd    0x0000000001c6c000
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 37 (in hex `0x25`).
- **Registers:**  `rax` was `0x25` and is now `0x0`. `rip` was `0x7ff7a5e51500` and is now `0x7ff7a5e51502`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 63, line 119: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51502 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e51506     <main.main_Pop_Regi…
  rbx 0xa9a040           11116608               r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                     r13 0xfffffff          268435455              es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x0000000000798840    0x0000000000000001
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a5e51510
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 32 = 6291056 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe70`. `rip` was `0x7ff7a5e51502` and is now `0x7ff7a5e51506`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 60 of 63, line 120: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51506 <main.main_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e51508     <main.main_Pop_Regi…
  rbx 0xa9a040           11116608               r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x400c0            262336                 ds     0x2b               43
  rdi 0x2e               46                   * r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7a5e57040
0x5ffe88:    0x00007ff7a5e510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a5e51510    0x00000000005ffedc
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 7964736 (in hex `0x798840`). Then `rsp` becomes 8 larger: `0x5ffe70` becomes `0x5ffe78`.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe78`. `r13` was `0xfffffff` and is now `0x798840`. `rip` was `0x7ff7a5e51506` and is now `0x7ff7a5e51508`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe70`. There stood `40 88 79 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 61 of 63, line 121: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a5e51508 <main.main_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e5150a     <main.main_Pop_Regi…
  rbx 0xa9a040           11116608               r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7a5e57040    0x00007ff7a5e510c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a5e51510
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x400c0` and is now `0x1`. `rip` was `0x7ff7a5e51508` and is now `0x7ff7a5e5150a`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 62 of 63, line 122: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5150a <main.main_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e5150b     <main.main_Pop_Regi…
* rbx 0x7ff7a5e57040     140701616926784        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7a5e510c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7a5e51510    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7a5e57040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xa9a040` and is now `0x7ff7a5e57040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7a5e5150a` and is now `0x7ff7a5e5150b`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 e5 a5 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 63, line 123: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7a5e5150b <main.main_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7a5e510c9     <__tmainCRTStartup+…
  rbx 0x7ff7a5e57040     140701616926784        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x798840           7964736                es     0x2b               43
  rbp 0x7ff7a5e57048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7987d0           7964624                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7a5e51510
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/45xb 0x7ff7a5e53000
0x7ff7a5e53000 <__data_start__>:    0x25    0x73    0x20    0x6d    0x65    0x6d    0x6f    0x72
0x7ff7a5e53008 <__data_start__+8>:    0x79    0x3a    0x20    0x25    0x64    0x20    0x74    0x69
0x7ff7a5e53010 <__data_start__+16>:    0x63    0x6b    0x73    0x20    0x66    0x6f    0x72    0x20
0x7ff7a5e53018 <__data_start__+24>:    0x65    0x61    0x63    0x68    0x20    0x72    0x65    0x61
0x7ff7a5e53020 <__data_start__+32>:    0x64    0x0a    0x00    0x6e    0x65    0x61    0x72    0x00
0x7ff7a5e53028 <Word_Far>:    0x66    0x61    0x72    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7a5e510c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7a5e5150b` and is now `0x7ff7a5e510c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 e5 a5 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

[Back to Week 12](WEEK012.md)
