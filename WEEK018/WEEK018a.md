# Week 18a: Every Line and Every Step in GDB

This is the second notebook of [Week 18](WEEK018.md), *Encoding: How an Instruction Becomes Bytes*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `byhand.asm`: the source code

```nasm
;
; FILE: byhand.asm
;
; DESCRIPTION:
; A program without a single mnemonic. The bytes were made by hand.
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
; @brief   Gives 42 to Windows.
;
; @details NASM only copies these bytes into the file. The processor does the rest.
;
; @param   None
; @retval  eax  the number 42
;
main:
.main_Start:
  db        0xB8, 0x28, 0x00, 0x00, 0x00                        ; mov eax, 40
  db        0x83, 0xC0, 0x02                                    ; add eax, 2
  db        0xC3                                                ; ret
```

Every line in words:

| **Line** | **Code**                          | **What it does**                                             |
| -------- | --------------------------------- | ------------------------------------------------------------ |
| 12       | `global main`                     | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `section .text`                   | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 28       | `main:`                           | The function `main` begins here. What it does: Gives 42 to Windows. |
| 29       | `.main_Start:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Start`. |
| 30       | `db 0xB8, 0x28, 0x00, 0x00, 0x00` | It writes 5 numbers into memory. `db` means 1 byte for each number. |
| 31       | `db 0x83, 0xC0, 0x02`             | It writes 3 numbers into memory. `db` means 1 byte for each number. |
| 32       | `db 0xC3`                         | It writes a number into memory. `db` means 1 byte for each number. |

## `byhand` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK018
PS> nasm -f win64 byhand.asm
PS> gcc byhand.obj -o byhand.exe
PS> gdb -q .\byhand.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff652591450 in main ()
(gdb) x/i $rip
=> 0x7ff652591450 <main>:    mov    eax,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 18 byhand
```

#### Step 1 of 3, line 30: `db 0xB8, 0x28, 0x00, 0x00, 0x00`

*mov eax, 40*

```text
(gdb) x/i $rip
=> 0x7ff652591450 <main>:    mov    eax,0x28
(gdb) stepi
(gdb) info registers
* rax 0x28               40                     r8  0x747190           7631248              * rip    0x7ff652591455     <main+5>
  rbx 0x7ff652597040     140695920275520        r9  0x743628           7616040                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xde197fad2b7e     244201097603966        cs     0x33               51
  rdx 0x73af90           7581584                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x73af90           7581584                es     0x2b               43
  rbp 0x7ff652597048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x73de50           7593552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6525910c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff652591460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It puts the number 40 (in hex `0x28`) into `eax`. That fills 4 bytes. Before, `eax` held `0x52597170`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff652597170` and is now `0x28`. `rip` was `0x7ff652591450` and is now `0x7ff652591455`. The instruction is 5 bytes long (`b8 28 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 2 of 3, line 31: `db 0x83, 0xC0, 0x02`

*add eax, 2*

```text
(gdb) x/i $rip
=> 0x7ff652591455 <main+5>:    add    eax,0x2
(gdb) stepi
(gdb) info registers
* rax 0x2a               42                     r8  0x747190           7631248              * rip    0x7ff652591458     <main+8>
  rbx 0x7ff652597040     140695920275520        r9  0x743628           7616040              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xde197fad2b7e     244201097603966        cs     0x33               51
  rdx 0x73af90           7581584                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x73af90           7581584                es     0x2b               43
  rbp 0x7ff652597048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe88           0x5ffe88               r15 0x73de50           7593552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6525910c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff652591460    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `eax` held 40 (in hex `0x28`). The processor calculates 40 + 2 = 42 and puts the result into `eax`.
- **Registers:**  `rax` was `0x28` and is now `0x2a`. `rip` was `0x7ff652591455` and is now `0x7ff652591458`. The instruction is 3 bytes long (`83 c0 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 3, line 32: `db 0xC3`

*ret*

```text
(gdb) x/i $rip
=> 0x7ff652591458 <main+8>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r8  0x747190           7631248              * rip    0x7ff6525910c9     <__tmainCRTStartup+…
  rbx 0x7ff652597040     140695920275520        r9  0x743628           7616040                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xde197fad2b7e     244201097603966        cs     0x33               51
  rdx 0x73af90           7581584                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x73af90           7581584                es     0x2b               43
  rbp 0x7ff652597048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x73de50           7593552                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff652591460
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6525910c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff652591458` and is now `0x7ff6525910c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 59 52 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `inside.asm`: the source code

```nasm
;
; FILE: inside.asm
;
; DESCRIPTION:
; A program that shows the bytes of its own instructions.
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
Text_Byte:
  db        "%02X ", 0                                          ; one byte
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Four instructions that never run.
;
; @details They are only here to be looked at.
;
; @param   None
; @retval  None
;
Sample:
.Sample_Start:
  mov       eax, 5                                              ; put 5 into eax
  mov       ecx, 5                                              ; put 5 into ecx
  add       eax, ecx                                            ; add ecx to eax
  ret                                                           ; return to caller
.Sample_End:

;
; @brief   Shows every byte of Sample.
;
; @details Code is only memory. So a program can read it like any other bytes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Sample]                                       ; load address of the first byte
  lea       r12, [Sample.Sample_End]                            ; load address behind the last byte
.main_Next:
  lea       rcx, [Text_Byte]                                    ; load address of the text
  movzx     edx, byte [rbx]                                     ; load one byte of code
  call      printf                                              ; show it
  inc       rbx                                                 ; go to the next byte
  cmp       rbx, r12                                            ; compare with the end
  jne       .main_Next                                          ; repeat for all bytes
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

| **Line** | **Code**                       | **What it does**                                             |
| -------- | ------------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`                  | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                  | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text_Byte:`                   | A name for the memory that follows. In the code, `Text_Byte` is the address of its first byte, and `[Text_Byte]` is what lies there. |
| 24       | `db "%02X ", 0`                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 25       | `Text_End:`                    | A name for the memory that follows. In the code, `Text_End` is the address of its first byte, and `[Text_End]` is what lies there. |
| 26       | `db 10, 0`                     | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 32       | `section .text`                | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `Sample:`                      | The function `Sample` begins here. What it does: Four instructions that never run. |
| 43       | `.Sample_Start:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Sample_Start`. |
| 44       | `mov eax, 5`                   | It puts the number 5 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 45       | `mov ecx, 5`                   | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 46       | `add eax, ecx`                 | It adds the number in `ecx` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 47       | `ret`                          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 48       | `.Sample_End:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Sample_End`. |
| 58       | `main:`                        | The function `main` begins here. What it does: Shows every byte of Sample. |
| 59       | `.main_Push_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 60       | `push rbx`                     | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 61       | `push r12`                     | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `sub rsp, 40`                  | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 63       | `lea rbx, [Sample]`            | It works out the address of `Sample` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `lea r12, [Sample.Sample_End]` | It works out the address the distance of the field `Sample.Sample_End` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `.main_Next:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 66       | `lea rcx, [Text_Byte]`         | It works out the address of `Text_Byte` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `movzx edx, byte [rbx]`        | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 68       | `call printf`                  | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 69       | `inc rbx`                      | It adds 1 to `rbx` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 70       | `cmp rbx, r12`                 | It compares the number in `rbx` (8 bytes) with the number in `r12`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 71       | `jne .main_Next`               | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 72       | `lea rcx, [Text_End]`          | It works out the address of `Text_End` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `call printf`                  | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 74       | `.main_Pop_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 75       | `xor eax, eax`                 | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 76       | `add rsp, 40`                  | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 77       | `pop r12`                      | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 78       | `pop rbx`                      | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 79       | `ret`                          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `inside` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK018
PS> nasm -f win64 inside.asm
PS> gcc inside.obj -o inside.exe
PS> gdb -q .\inside.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff67007145d in main ()
(gdb) x/i $rip
=> 0x7ff67007145d <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 18 inside
```

#### Step 1 of 90, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff67007145d <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff670077170     140696418218352        r8  0x6ebc00           7257088              * rip    0x7ff67007145e     <main+1>
  rbx 0x7ff670077040     140696418218048        r9  0x6ebaa8           7256744                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x705fe81f7347     123557218579271        cs     0x33               51
  rdx 0x6e87b0           7243696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6700714a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff670077040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff67007145d` and is now `0x7ff67007145e`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 07 70 f6 7f 00 00`. As a number that is `0x7ff670077040`.

#### Step 2 of 90, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff67007145e <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff670077170     140696418218352        r8  0x6ebc00           7257088              * rip    0x7ff670071460     <main+3>
  rbx 0x7ff670077040     140696418218048        r9  0x6ebaa8           7256744                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x705fe81f7347     123557218579271        cs     0x33               51
  rdx 0x6e87b0           7243696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff670077040
0x5ffe88:    0x00007ff6700710c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6700714a0    0x00000000005ffedc
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff67007145e` and is now `0x7ff670071460`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 90, line 62: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff670071460 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff670077170     140696418218352        r8  0x6ebc00           7257088              * rip    0x7ff670071464     <main+7>
  rbx 0x7ff670077040     140696418218048        r9  0x6ebaa8           7256744                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x705fe81f7347     123557218579271        cs     0x33               51
  rdx 0x6e87b0           7243696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff670071460` and is now `0x7ff670071464`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 90, line 63: `lea rbx, [Sample]`

*load address of the first byte*

```text
(gdb) x/i $rip
=> 0x7ff670071464 <main+7>:    lea    rbx,[rip+0xffffffffffffffe5]        # 0x7ff670071450 <Sample.Sample_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff670077170     140696418218352        r8  0x6ebc00           7257088              * rip    0x7ff67007146b     <main+14>
* rbx 0x7ff670071450     140696418194512        r9  0x6ebaa8           7256744                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x705fe81f7347     123557218579271        cs     0x33               51
  rdx 0x6e87b0           7243696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670071450` goes into `rbx`.
- **Registers:**  `rbx` was `0x7ff670077040` and is now `0x7ff670071450`. `rip` was `0x7ff670071464` and is now `0x7ff67007146b`. The instruction is 7 bytes long (`48 8d 1d e5 ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 90, line 64: `lea r12, [Sample.Sample_End]`

*load address behind the last byte*

```text
(gdb) x/i $rip
=> 0x7ff67007146b <main+14>:    lea    r12,[rip+0xffffffffffffffeb]        # 0x7ff67007145d <main>
(gdb) stepi
(gdb) info registers
  rax 0x7ff670077170     140696418218352        r8  0x6ebc00           7257088              * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff670071450     140696418194512        r9  0x6ebaa8           7256744                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x705fe81f7347     123557218579271        cs     0x33               51
  rdx 0x6e87b0           7243696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff67007145d` goes into `r12`.
- **Registers:**  `r12` was `0x1` and is now `0x7ff67007145d`. `rip` was `0x7ff67007146b` and is now `0x7ff670071472`. The instruction is 7 bytes long (`4c 8d 25 eb ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff670077170     140696418218352        r8  0x6ebc00           7257088              * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff670071450     140696418194512        r9  0x6ebaa8           7256744                eflags 0x206              [ PF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x705fe81f7347     123557218579271        cs     0x33               51
  rdx 0x6e87b0           7243696                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff670071450
0x7ff670071450 <Sample.Sample_Start>:    0xb8
(gdb) stepi
(gdb) info registers
  rax 0x7ff670077170     140696418218352        r8  0x6ebc00           7257088              * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff670071450     140696418194512        r9  0x6ebaa8           7256744                eflags 0x206              [ PF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x705fe81f7347     123557218579271        cs     0x33               51
* rdx 0xb8               184                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff670071450
0x7ff670071450 <Sample.Sample_Start>:    0xb8
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff670071450`. That is the address: `0x7ff670071450`. It takes the small number `0xb8` (with a sign that is -72) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 184 (in hex `0xb8`).
- **Registers:**  `rdx` was `0x6e87b0` and is now `0xb8`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff670071450`: `b8`. The lowest byte stands first. Reading does not change them.

#### Step 8 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff670071450     140696418194512      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000b8
0x5ffe60:    0x00000000006ebc00    0x00000000006ebaa8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff670077170` and is now `0x3`. `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0xb8` and is now `0x10000`. `r8` was `0x6ebc00` and is now `0x7ffffffffffffffc`. `r9` was `0x6ebaa8` and is now `0x2042`. `r10` was `0x705fe81f7347` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff670071451     140696418194513        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000b8
0x5ffe60:    0x00000000006ebc00    0x00000000006ebaa8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff670071450`. `inc` adds 1, and now it holds `0x7ff670071451`.
- **Registers:**  `rbx` was `0x7ff670071450` and is now `0x7ff670071451`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff670071451     140696418194513        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000b8
0x5ffe60:    0x00000000006ebc00    0x00000000006ebaa8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff670071451`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff670071451 − 0x7ff67007145d = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff670071451     140696418194513        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000b8
0x5ffe60:    0x00000000006ebc00    0x00000000006ebaa8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff670071451     140696418194513        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000b8
0x5ffe60:    0x00000000006ebc00    0x00000000006ebaa8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff670071451
0x7ff670071451 <Sample.Sample_Start+1>:    0x05
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff670071451     140696418194513        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x1                1                      cs     0x33               51
* rdx 0x5                5                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000b8
0x5ffe60:    0x00000000006ebc00    0x00000000006ebaa8
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff670071451
0x7ff670071451 <Sample.Sample_Start+1>:    0x05
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff670071451`. That is the address: `0x7ff670071451`. It takes the small number `5` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `rdx` was `0x10000` and is now `0x5`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff670071451`: `05`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff670071451     140696418194513        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000005
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0x5` and is now `0x10000`. `r10` was `0x1` and is now `0x5ffa6f`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff670071452     140696418194514        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000005
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff670071451`. `inc` adds 1, and now it holds `0x7ff670071452`.
- **Registers:**  `rbx` was `0x7ff670071451` and is now `0x7ff670071452`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff670071452     140696418194514        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000005
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff670071452`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff670071452 − 0x7ff67007145d = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff670071452     140696418194514        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000005
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff670071452     140696418194514        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000005
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff670071452
0x7ff670071452 <Sample.Sample_Start+2>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff670071452     140696418194514        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000005
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff670071452
0x7ff670071452 <Sample.Sample_Start+2>:    0x00
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff670071452`. That is the address: `0x7ff670071452`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff670071452`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 20 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff670071452     140696418194514        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff670071453     140696418194515        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff670071452`. `inc` adds 1, and now it holds `0x7ff670071453`.
- **Registers:**  `rbx` was `0x7ff670071452` and is now `0x7ff670071453`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff670071453     140696418194515        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff670071453`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff670071453 − 0x7ff67007145d = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff670071453     140696418194515        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff670071453     140696418194515        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff670071453
0x7ff670071453 <Sample.Sample_Start+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff670071453     140696418194515        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff670071453
0x7ff670071453 <Sample.Sample_Start+3>:    0x00
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff670071453`. That is the address: `0x7ff670071453`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff670071453`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 26 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff670071453     140696418194515        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff670071454     140696418194516        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff670071453`. `inc` adds 1, and now it holds `0x7ff670071454`.
- **Registers:**  `rbx` was `0x7ff670071453` and is now `0x7ff670071454`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff670071454     140696418194516        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff670071454`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff670071454 − 0x7ff67007145d = -9. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff670071454     140696418194516        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff670071454     140696418194516        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff670071454
0x7ff670071454 <Sample.Sample_Start+4>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff670071454     140696418194516        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff670071454
0x7ff670071454 <Sample.Sample_Start+4>:    0x00
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff670071454`. That is the address: `0x7ff670071454`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff670071454`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 32 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff670071454     140696418194516        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff670071455     140696418194517        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff670071454`. `inc` adds 1, and now it holds `0x7ff670071455`.
- **Registers:**  `rbx` was `0x7ff670071454` and is now `0x7ff670071455`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff670071455     140696418194517        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff670071455`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff670071455 − 0x7ff67007145d = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff670071455     140696418194517        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff670071455     140696418194517        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff670071455
0x7ff670071455 <Sample.Sample_Start+5>:    0xb9
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff670071455     140696418194517        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0xb9               185                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff670071455
0x7ff670071455 <Sample.Sample_Start+5>:    0xb9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff670071455`. That is the address: `0x7ff670071455`. It takes the small number `0xb9` (with a sign that is -71) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 185 (in hex `0xb9`).
- **Registers:**  `rdx` was `0x10000` and is now `0xb9`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff670071455`: `b9`. The lowest byte stands first. Reading does not change them.

#### Step 38 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff670071455     140696418194517        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000b9
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0xb9` and is now `0x10000`. `r10` was `0x5ffa6f` and is now `0x5ffa6e`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff670071456     140696418194518        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000b9
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff670071455`. `inc` adds 1, and now it holds `0x7ff670071456`.
- **Registers:**  `rbx` was `0x7ff670071455` and is now `0x7ff670071456`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff670071456     140696418194518        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000b9
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff670071456`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff670071456 − 0x7ff67007145d = -7. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff670071456     140696418194518        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000b9
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff670071456     140696418194518        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000b9
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff670071456
0x7ff670071456 <Sample.Sample_Start+6>:    0x05
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff670071456     140696418194518        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x5                5                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000b9
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff670071456
0x7ff670071456 <Sample.Sample_Start+6>:    0x05
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff670071456`. That is the address: `0x7ff670071456`. It takes the small number `5` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `5`.
- **Registers:**  `rdx` was `0x10000` and is now `0x5`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff670071456`: `05`. The lowest byte stands first. Reading does not change them.

#### Step 44 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff670071456     140696418194518        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000005
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0x5` and is now `0x10000`. `r10` was `0x5ffa6e` and is now `0x5ffa6f`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff670071457     140696418194519        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000005
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff670071456`. `inc` adds 1, and now it holds `0x7ff670071457`.
- **Registers:**  `rbx` was `0x7ff670071456` and is now `0x7ff670071457`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff670071457     140696418194519        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000005
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff670071457`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff670071457 − 0x7ff67007145d = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff670071457     140696418194519        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000005
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff670071457     140696418194519        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000005
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff670071457
0x7ff670071457 <Sample.Sample_Start+7>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff670071457     140696418194519        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000005
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff670071457
0x7ff670071457 <Sample.Sample_Start+7>:    0x00
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff670071457`. That is the address: `0x7ff670071457`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff670071457`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 50 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff670071457     140696418194519        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff670071458     140696418194520        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff670071457`. `inc` adds 1, and now it holds `0x7ff670071458`.
- **Registers:**  `rbx` was `0x7ff670071457` and is now `0x7ff670071458`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff670071458     140696418194520        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff670071458`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff670071458 − 0x7ff67007145d = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff670071458     140696418194520        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff670071458     140696418194520        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff670071458
0x7ff670071458 <Sample.Sample_Start+8>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff670071458     140696418194520        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff670071458
0x7ff670071458 <Sample.Sample_Start+8>:    0x00
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff670071458`. That is the address: `0x7ff670071458`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff670071458`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 56 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff670071458     140696418194520        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff670071459     140696418194521        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff670071458`. `inc` adds 1, and now it holds `0x7ff670071459`.
- **Registers:**  `rbx` was `0x7ff670071458` and is now `0x7ff670071459`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff670071459     140696418194521        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff670071459`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff670071459 − 0x7ff67007145d = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff670071459     140696418194521        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff670071459     140696418194521        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff670071459
0x7ff670071459 <Sample.Sample_Start+9>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff670071459     140696418194521        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff670071459
0x7ff670071459 <Sample.Sample_Start+9>:    0x00
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff670071459`. That is the address: `0x7ff670071459`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff670071459`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 62 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff670071459     140696418194521        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff67007145a     140696418194522        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff670071459`. `inc` adds 1, and now it holds `0x7ff67007145a`.
- **Registers:**  `rbx` was `0x7ff670071459` and is now `0x7ff67007145a`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff67007145a     140696418194522        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff67007145a`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff67007145a − 0x7ff67007145d = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff67007145a     140696418194522        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff67007145a     140696418194522        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff67007145a
0x7ff67007145a <Sample.Sample_Start+10>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff67007145a     140696418194522        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff67007145a
0x7ff67007145a <Sample.Sample_Start+10>:    0x01
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff67007145a`. That is the address: `0x7ff67007145a`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff67007145a`: `01`. The lowest byte stands first. Reading does not change them.

#### Step 68 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff67007145a     140696418194522        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 69 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff67007145b     140696418194523        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff67007145a`. `inc` adds 1, and now it holds `0x7ff67007145b`.
- **Registers:**  `rbx` was `0x7ff67007145a` and is now `0x7ff67007145b`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff67007145b     140696418194523        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff67007145b`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff67007145b − 0x7ff67007145d = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff67007145b     140696418194523        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff67007145b     140696418194523        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff67007145b
0x7ff67007145b <Sample.Sample_Start+11>:    0xc8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff67007145b     140696418194523        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0xc8               200                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff67007145b
0x7ff67007145b <Sample.Sample_Start+11>:    0xc8
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff67007145b`. That is the address: `0x7ff67007145b`. It takes the small number `0xc8` (with a sign that is -56) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 200 (in hex `0xc8`).
- **Registers:**  `rdx` was `0x10000` and is now `0xc8`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff67007145b`: `c8`. The lowest byte stands first. Reading does not change them.

#### Step 74 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff67007145b     140696418194523        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000c8
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0xc8` and is now `0x10000`. `r10` was `0x5ffa6f` and is now `0x5ffa6e`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff67007145c     140696418194524        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000c8
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff67007145b`. `inc` adds 1, and now it holds `0x7ff67007145c`.
- **Registers:**  `rbx` was `0x7ff67007145b` and is now `0x7ff67007145c`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff67007145c     140696418194524        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000c8
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff67007145c`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff67007145c − 0x7ff67007145d = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071472     <main.main_Next>
  rbx 0x7ff67007145c     140696418194524        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000c8
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071472`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 90, line 66: `lea rcx, [Text_Byte]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff670071472 <main.main_Next>:    lea    rcx,[rip+0x1b87]        # 0x7ff670073000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071479     <main.main_Next+7>
  rbx 0x7ff67007145c     140696418194524        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff670073000     140696418201600        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000c8
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073000`. `rip` was `0x7ff670071472` and is now `0x7ff670071479`. The instruction is 7 bytes long (`48 8d 0d 87 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 90, line 67: `movzx edx, byte [rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff670071479 <main.main_Next+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff67007145c
0x7ff67007145c <Sample.Sample_Start+12>:    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007147c     <main.main_Next+10>
  rbx 0x7ff67007145c     140696418194524        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff670073000     140696418201600        r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0xc3               195                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000c8
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/1xb 0x7ff67007145c
0x7ff67007145c <Sample.Sample_Start+12>:    0xc3
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff67007145c`. That is the address: `0x7ff67007145c`. It takes the small number `0xc3` (with a sign that is -61) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 195 (in hex `0xc3`).
- **Registers:**  `rdx` was `0x10000` and is now `0xc3`. `rip` was `0x7ff670071479` and is now `0x7ff67007147c`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff67007145c`: `c3`. The lowest byte stands first. Reading does not change them.

#### Step 80 of 90, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff67007147c <main.main_Next+10>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071481     <main.main_Next+15>
  rbx 0x7ff67007145c     140696418194524        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000c3
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff670073000` and is now `0x5ffda0`. `rdx` was `0xc3` and is now `0x10000`. `rip` was `0x7ff67007147c` and is now `0x7ff670071481`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 81 of 90, line 69: `inc rbx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff670071481 <main.main_Next+15>:    inc    rbx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071484     <main.main_Next+18>
* rbx 0x7ff67007145d     140696418194525        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000c3
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rbx` held `0x7ff67007145c`. `inc` adds 1, and now it holds `0x7ff67007145d`.
- **Registers:**  `rbx` was `0x7ff67007145c` and is now `0x7ff67007145d`. `rip` was `0x7ff670071481` and is now `0x7ff670071484`. The instruction is 3 bytes long (`48 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 90, line 70: `cmp rbx, r12`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff670071484 <main.main_Next+18>:    cmp    rbx,r12
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071487     <main.main_Next+21>
  rbx 0x7ff67007145d     140696418194525        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000c3
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff67007145d`, with `r12`, which holds `0x7ff67007145d`. Secretly it subtracts: 0x7ff67007145d − 0x7ff67007145d = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff670071484` and is now `0x7ff670071487`. The instruction is 3 bytes long (`4c 39 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 90, line 71: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff670071487 <main.main_Next+21>:    jne    0x7ff670071472 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071489     <main.main_Next+23>
  rbx 0x7ff67007145d     140696418194525        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000c3
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff670071487` and is now `0x7ff670071489`. The instruction is 2 bytes long (`75 e9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 90, line 72: `lea rcx, [Text_End]`

*load address of the new line*

```text
(gdb) x/i $rip
=> 0x7ff670071489 <main.main_Next+23>:    lea    rcx,[rip+0x1b76]        # 0x7ff670073006 <Text_End>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071490     <main.main_Next+30>
  rbx 0x7ff67007145d     140696418194525        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff670073006     140696418201606        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x00000000000000c3
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff670073006` goes into `rcx`. This is the address of `Text_End`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff670073006`. `rip` was `0x7ff670071489` and is now `0x7ff670071490`. The instruction is 7 bytes long (`48 8d 0d 76 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 90, line 73: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff670071490 <main.main_Next+30>:    call   0x7ff6700725e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071495     <main.main_Pop_Regi…
  rbx 0x7ff67007145d     140696418194525        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x6e9848           7247944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x1`. `rcx` was `0x7ff670073006` and is now `0x5ffda0`. `r10` was `0x5ffa6e` and is now `0x6e9848`. `rip` was `0x7ff670071490` and is now `0x7ff670071495`. The instruction is 5 bytes long (`e8 4b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 86 of 90, line 75: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff670071495 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff670071497     <main.main_Pop_Regi…
  rbx 0x7ff67007145d     140696418194525        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x6e9848           7247944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff670077040    0x0000000000010000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff670071495` and is now `0x7ff670071497`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 90, line 76: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff670071497 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007149b     <main.main_Pop_Regi…
  rbx 0x7ff67007145d     140696418194525        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x6e9848           7247944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff67007145d     140696418194525        ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff670077040
0x5ffe88:    0x00007ff6700710c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6700714a0    0x00000000005ffedc
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff670071497` and is now `0x7ff67007149b`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 88 of 90, line 77: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff67007149b <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007149d     <main.main_Pop_Regi…
  rbx 0x7ff67007145d     140696418194525        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x6e9848           7247944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff670077040    0x00007ff6700710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6700714a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x7ff67007145d` and is now `0x1`. `rip` was `0x7ff67007149b` and is now `0x7ff67007149d`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 89 of 90, line 78: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff67007149d <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff67007149e     <main.main_Pop_Regi…
* rbx 0x7ff670077040     140696418218048        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x6e9848           7247944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6700710c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6700714a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff670077040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x7ff67007145d` and is now `0x7ff670077040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff67007149d` and is now `0x7ff67007149e`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 07 70 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 90 of 90, line 79: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff67007149e <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6700710c9     <__tmainCRTStartup+…
  rbx 0x7ff670077040     140696418218048        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x6e9848           7247944                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x6e87b0           7243696                es     0x2b               43
  rbp 0x7ff670077048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6e8740           7243584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6700714a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/8xb 0x7ff670073000
0x7ff670073000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6700710c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff67007149e` and is now `0x7ff6700710c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 07 70 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**4 lines did not run.** Nothing in our recording leads there. You find the words for each line above:

`44` `mov eax, 5`<br>`45` `mov ecx, 5`<br>`46` `add eax, ecx`<br>`47` `ret`

---

## More Programs

The extra book [14-encoding.pdf](../textbook/steps/14-encoding.pdf) shows the steps of the other programs of this chapter, too: `broken` (3), `decode` (4), `fixed` (3), `handmade` (4).

[Back to Week 18](WEEK018.md)
