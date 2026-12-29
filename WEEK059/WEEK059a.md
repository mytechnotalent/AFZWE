# Week 59a: Every Line and Every Step in GDB

This is the second notebook of [Week 59](WEEK059.md), *Floating-Point Numbers: Sign, Exponent and Fraction*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `bits.asm`: the source code

```nasm
;
; FILE: bits.asm
;
; DESCRIPTION:
; Cuts three numbers with a point into their parts.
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
Numbers:
  dd        1.0, -2.5, 0.1                                      ; three numbers with a point
Text:
  db        "%08X  sign %d  exponent %3d  ", 0                  ; first part of a line
Text_Rest:
  db        "fraction %06X", 10, 0                              ; second part of a line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the bits of three floats.
;
; @details 1 bit for the sign, 8 for the exponent, 23 for the fraction.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with number 0
.main_Next:
  lea       rax, [Numbers]                                      ; load address of the list
  mov       r12d, [rax+rbx*4]                                   ; load the bits, not the number
  mov       edx, r12d                                           ; load all bits
  mov       r8d, r12d                                           ; load them again
  shr       r8d, 31                                             ; keep only the sign
  mov       r9d, r12d                                           ; load them again
  shr       r9d, 23                                             ; move the exponent to the right
  and       r9d, 0xFF                                           ; keep its 8 bits
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Text_Rest]                                    ; load address of the line
  mov       edx, r12d                                           ; load all bits
  and       edx, 0x7FFFFF                                       ; keep the lowest 23 bits
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next number
  cmp       ebx, 3                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                             | **What it does**                                             |
| -------- | ------------------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`                        | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                      | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                        | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                      | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Numbers:`                           | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 24       | `dd 1.0, -2.5, 0.1`                  | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 25       | `Text:`                              | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "%08X sign %d exponent %3d ", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 27       | `Text_Rest:`                         | A name for the memory that follows. In the code, `Text_Rest` is the address of its first byte, and `[Text_Rest]` is what lies there. |
| 28       | `db "fraction %06X", 10, 0`          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                      | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                              | The function `main` begins here. What it does: Shows the bits of three floats. |
| 45       | `.main_Push_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `push rbx`                           | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `push r12`                           | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `sub rsp, 40`                        | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 49       | `xor ebx, ebx`                       | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 50       | `.main_Next:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 51       | `lea rax, [Numbers]`                 | It works out the address of `Numbers` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 52       | `mov r12d, [rax+rbx*4]`              | It goes to the memory at the address in `rax` plus `rbx` times 4, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 53       | `mov edx, r12d`                      | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 54       | `mov r8d, r12d`                      | It copies the number in `r12d` into `r8d`. `r12d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 55       | `shr r8d, 31`                        | It moves all bits of `r8d` 31 places to the right. Zeros come in at the left. Writing to `r8d` sets the upper half of `r8` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 56       | `mov r9d, r12d`                      | It copies the number in `r12d` into `r9d`. `r12d` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 57       | `shr r9d, 23`                        | It moves all bits of `r9d` 23 places to the right. Zeros come in at the left. That is the same as dividing by 8388608, and the rest is lost. Writing to `r9d` sets the upper half of `r9` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 58       | `and r9d, 0xFF`                      | It keeps the bits of `r9d` where the number `0xFF` (255) also has a 1, and sets all others to 0. Writing to `r9d` sets the upper half of `r9` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 59       | `lea rcx, [Text]`                    | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `call printf`                        | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 61       | `lea rcx, [Text_Rest]`               | It works out the address of `Text_Rest` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `mov edx, r12d`                      | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 63       | `and edx, 0x7FFFFF`                  | It keeps the bits of `edx` where the number `0x7FFFFF` (8388607) also has a 1, and sets all others to 0. Writing to `edx` sets the upper half of `rdx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 64       | `call printf`                        | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 65       | `inc ebx`                            | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 66       | `cmp ebx, 3`                         | It compares the number in `ebx` (4 bytes) with the number 3. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 67       | `jl .main_Next`                      | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 68       | `.main_Pop_Registers:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 69       | `xor eax, eax`                       | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 70       | `add rsp, 40`                        | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 71       | `pop r12`                            | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 72       | `pop rbx`                            | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 73       | `ret`                                | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `bits` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK059
PS> nasm -f win64 bits.asm
PS> gcc bits.obj -o bits.exe
PS> gdb -q .\bits.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6aaa11450 in main ()
(gdb) x/i $rip
=> 0x7ff6aaa11450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 59 bits
```

#### Step 1 of 60, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa17170     140697401389424        r8  0x6b6dd0           7040464              * rip    0x7ff6aaa11451     <main+1>
  rbx 0x7ff6aaa17040     140697401389120        r9  0x6b2f38           7024440                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x49c5252d9b39     81111081130809         cs     0x33               51
  rdx 0x6adf50           7003984                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6aaa114b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6aaa17040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6aaa11450` and is now `0x7ff6aaa11451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 a1 aa f6 7f 00 00`. As a number that is `0x7ff6aaa17040`.

#### Step 2 of 60, line 47: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa17170     140697401389424        r8  0x6b6dd0           7040464              * rip    0x7ff6aaa11453     <main+3>
  rbx 0x7ff6aaa17040     140697401389120        r9  0x6b2f38           7024440                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x49c5252d9b39     81111081130809         cs     0x33               51
  rdx 0x6adf50           7003984                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6aaa17040
0x5ffe88:    0x00007ff6aaa110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6aaa114b0    0x00000000005ffedc
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff6aaa11451` and is now `0x7ff6aaa11453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 60, line 48: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa17170     140697401389424        r8  0x6b6dd0           7040464              * rip    0x7ff6aaa11457     <main+7>
  rbx 0x7ff6aaa17040     140697401389120        r9  0x6b2f38           7024440                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x49c5252d9b39     81111081130809         cs     0x33               51
  rdx 0x6adf50           7003984                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff6aaa11453` and is now `0x7ff6aaa11457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 60, line 49: `xor ebx, ebx`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11457 <main+7>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa17170     140697401389424        r8  0x6b6dd0           7040464              * rip    0x7ff6aaa11459     <main.main_Next>
* rbx 0x0                0                      r9  0x6b2f38           7024440              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x49c5252d9b39     81111081130809         cs     0x33               51
  rdx 0x6adf50           7003984                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0xaaa17040`.
- **Registers:**  `rbx` was `0x7ff6aaa17040` and is now `0x0`. `rip` was `0x7ff6aaa11457` and is now `0x7ff6aaa11459`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 60, line 51: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11459 <main.main_Next>:    lea    rax,[rip+0x1ba0]        # 0x7ff6aaa13000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6aaa13000     140697401372672        r8  0x6b6dd0           7040464              * rip    0x7ff6aaa11460     <main.main_Next+7>
  rbx 0x0                0                      r9  0x6b2f38           7024440                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x49c5252d9b39     81111081130809         cs     0x33               51
  rdx 0x6adf50           7003984                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6aaa13000` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x7ff6aaa17170` and is now `0x7ff6aaa13000`. `rip` was `0x7ff6aaa11459` and is now `0x7ff6aaa11460`. The instruction is 7 bytes long (`48 8d 05 a0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 60, line 52: `mov r12d, [rax+rbx*4]`

*load the bits, not the number*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11460 <main.main_Next+7>:    mov    r12d,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x6b6dd0           7040464              * rip    0x7ff6aaa11464     <main.main_Next+11>
  rbx 0x0                0                      r9  0x6b2f38           7024440                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x49c5252d9b39     81111081130809         cs     0x33               51
  rdx 0x6adf50           7003984                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/4xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6aaa13000` and `rbx` holds `0`. It calculates `rax+rbx*4` and gets `0x7ff6aaa13000`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `r12d`. The number is `0x3f800000`. Before, `r12d` held `1`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x3f800000`. `rip` was `0x7ff6aaa11460` and is now `0x7ff6aaa11464`. The instruction is 4 bytes long (`44 8b 24 98`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6aaa13000` (`Numbers`): `00 00 80 3f`. The lowest byte stands first. Reading does not change them. As a number that is `0x3f800000`.

#### Step 7 of 60, line 53: `mov edx, r12d`

*load all bits*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11464 <main.main_Next+11>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x6b6dd0           7040464              * rip    0x7ff6aaa11467     <main.main_Next+14>
  rbx 0x0                0                      r9  0x6b2f38           7024440                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x49c5252d9b39     81111081130809         cs     0x33               51
* rdx 0x3f800000         1065353216             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0x3f800000`. Before, `edx` held `0x6adf50`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6adf50` and is now `0x3f800000`. `rip` was `0x7ff6aaa11464` and is now `0x7ff6aaa11467`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 60, line 54: `mov r8d, r12d`

*load them again*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11467 <main.main_Next+14>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672      * r8  0x3f800000         1065353216           * rip    0x7ff6aaa1146a     <main.main_Next+17>
  rbx 0x0                0                      r9  0x6b2f38           7024440                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x49c5252d9b39     81111081130809         cs     0x33               51
  rdx 0x3f800000         1065353216             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `0x3f800000`. Before, `r8d` held `0x6b6dd0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x6b6dd0` and is now `0x3f800000`. `rip` was `0x7ff6aaa11467` and is now `0x7ff6aaa1146a`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 60, line 55: `shr r8d, 31`

*keep only the sign*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1146a <main.main_Next+17>:    shr    r8d,0x1f
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672      * r8  0x0                0                    * rip    0x7ff6aaa1146e     <main.main_Next+21>
  rbx 0x0                0                      r9  0x6b2f38           7024440                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x49c5252d9b39     81111081130809         cs     0x33               51
  rdx 0x3f800000         1065353216             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It moves all bits of `r8d` 31 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0011 1111 1000 0000 0000 0000 0000 0000 before = 0x3f8000000000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `r8` was `0x3f800000` and is now `0x0`. `rip` was `0x7ff6aaa1146a` and is now `0x7ff6aaa1146e`. The instruction is 4 bytes long (`41 c1 e8 1f`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 60, line 56: `mov r9d, r12d`

*load them again*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1146e <main.main_Next+21>:    mov    r9d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x0                0                    * rip    0x7ff6aaa11471     <main.main_Next+24>
  rbx 0x0                0                    * r9  0x3f800000         1065353216             eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x49c5252d9b39     81111081130809         cs     0x33               51
  rdx 0x3f800000         1065353216             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r9d`. The number is `0x3f800000`. Before, `r9d` held `0x6b2f38`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x6b2f38` and is now `0x3f800000`. `rip` was `0x7ff6aaa1146e` and is now `0x7ff6aaa11471`. The instruction is 3 bytes long (`45 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 60, line 57: `shr r9d, 23`

*move the exponent to the right*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11471 <main.main_Next+24>:    shr    r9d,0x17
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x0                0                    * rip    0x7ff6aaa11475     <main.main_Next+28>
  rbx 0x0                0                    * r9  0x7f               127                  * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x49c5252d9b39     81111081130809         cs     0x33               51
  rdx 0x3f800000         1065353216             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It moves all bits of `r9d` 23 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0011 1111 1000 0000 0000 0000 0000 0000 before = 0x3f8000000000 0000 0000 0000 0000 0000 0111 1111 after = 127`
- **Registers:**  `r9` was `0x3f800000` and is now `0x7f`. `rip` was `0x7ff6aaa11471` and is now `0x7ff6aaa11475`. The instruction is 4 bytes long (`41 c1 e9 17`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 60, line 58: `and r9d, 0xFF`

*keep its 8 bits*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11475 <main.main_Next+28>:    and    r9d,0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x0                0                    * rip    0x7ff6aaa1147c     <main.main_Next+35>
  rbx 0x0                0                      r9  0x7f               127                    eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x49c5252d9b39     81111081130809         cs     0x33               51
  rdx 0x3f800000         1065353216             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0111 1111 first0000 0000 0000 0000 0000 0000 1111 1111 second0000 0000 0000 0000 0000 0000 0111 1111 result = 127`
- **Registers:**  `rip` was `0x7ff6aaa11475` and is now `0x7ff6aaa1147c`. The instruction is 7 bytes long (`41 81 e1 ff 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 60, line 59: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1147c <main.main_Next+35>:    lea    rcx,[rip+0x1b89]        # 0x7ff6aaa1300c <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x0                0                    * rip    0x7ff6aaa11483     <main.main_Next+42>
  rbx 0x0                0                      r9  0x7f               127                    eflags 0x202              [ IF ]
* rcx 0x7ff6aaa1300c     140697401372684        r10 0x49c5252d9b39     81111081130809         cs     0x33               51
  rdx 0x3f800000         1065353216             r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6aaa1300c` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6aaa1300c`. `rip` was `0x7ff6aaa1147c` and is now `0x7ff6aaa11483`. The instruction is 7 bytes long (`48 8d 0d 89 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 60, line 60: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11483 <main.main_Next+42>:    call   0x7ff6aaa12600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11488     <main.main_Next+47>
  rbx 0x0                0                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x000000003f800000
0x5ffe60:    0x0000000000000000    0x000000000000007f
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6aaa13000` and is now `0x20`. `rcx` was `0x7ff6aaa1300c` and is now `0x5ffda0`. `rdx` was `0x3f800000` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x7f` and is now `0x2042`. `r10` was `0x49c5252d9b39` and is now `0x5ffa6d`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff6aaa11483` and is now `0x7ff6aaa11488`. The instruction is 5 bytes long (`e8 78 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 60, line 61: `lea rcx, [Text_Rest]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11488 <main.main_Next+47>:    lea    rcx,[rip+0x1b9b]        # 0x7ff6aaa1302a <Text_Rest>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa1148f     <main.main_Next+54>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff6aaa1302a     140697401372714        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x000000003f800000
0x5ffe60:    0x0000000000000000    0x000000000000007f
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6aaa1302a` goes into `rcx`. This is the address of `Text_Rest`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6aaa1302a`. `rip` was `0x7ff6aaa11488` and is now `0x7ff6aaa1148f`. The instruction is 7 bytes long (`48 8d 0d 9b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 60, line 62: `mov edx, r12d`

*load all bits*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1148f <main.main_Next+54>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11492     <main.main_Next+57>
  rbx 0x0                0                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6aaa1302a     140697401372714        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x3f800000         1065353216             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x000000003f800000
0x5ffe60:    0x0000000000000000    0x000000000000007f
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0x3f800000`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3f800000`. `rip` was `0x7ff6aaa1148f` and is now `0x7ff6aaa11492`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 60, line 63: `and edx, 0x7FFFFF`

*keep the lowest 23 bits*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11492 <main.main_Next+57>:    and    edx,0x7fffff
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11498     <main.main_Next+63>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6aaa1302a     140697401372714        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x000000003f800000
0x5ffe60:    0x0000000000000000    0x000000000000007f
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0011 1111 1000 0000 0000 0000 0000 0000 first0000 0000 0111 1111 1111 1111 1111 1111 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rdx` was `0x3f800000` and is now `0x0`. `rip` was `0x7ff6aaa11492` and is now `0x7ff6aaa11498`. The instruction is 6 bytes long (`81 e2 ff ff 7f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 60, line 64: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11498 <main.main_Next+63>:    call   0x7ff6aaa12600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa1149d     <main.main_Next+68>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x20` and is now `0x10`. `rcx` was `0x7ff6aaa1302a` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r10` was `0x5ffa6d` and is now `0x5ffa6f`. `rip` was `0x7ff6aaa11498` and is now `0x7ff6aaa1149d`. The instruction is 5 bytes long (`e8 63 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 60, line 65: `inc ebx`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1149d <main.main_Next+68>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa1149f     <main.main_Next+70>
* rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff6aaa1149d` and is now `0x7ff6aaa1149f`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 60, line 66: `cmp ebx, 3`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1149f <main.main_Next+70>:    cmp    ebx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa114a2     <main.main_Next+73>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `3`. Secretly it subtracts: 1 − 3 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6aaa1149f` and is now `0x7ff6aaa114a2`. The instruction is 3 bytes long (`83 fb 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 60, line 67: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6aaa114a2 <main.main_Next+73>:    jl     0x7ff6aaa11459 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11459     <main.main_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6aaa114a2` and is now `0x7ff6aaa11459`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 60, line 51: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11459 <main.main_Next>:    lea    rax,[rip+0x1ba0]        # 0x7ff6aaa13000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6aaa13000     140697401372672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11460     <main.main_Next+7>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3f800000         1065353216             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6aaa13000` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x10` and is now `0x7ff6aaa13000`. `rip` was `0x7ff6aaa11459` and is now `0x7ff6aaa11460`. The instruction is 7 bytes long (`48 8d 05 a0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 60, line 52: `mov r12d, [rax+rbx*4]`

*load the bits, not the number*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11460 <main.main_Next+7>:    mov    r12d,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x7ff6aaa13004
0x7ff6aaa13004 <__data_start__+4>:    0x00    0x00    0x20    0xc0
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11464     <main.main_Next+11>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/4xb 0x7ff6aaa13004
0x7ff6aaa13004 <__data_start__+4>:    0x00    0x00    0x20    0xc0
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6aaa13000` and `rbx` holds `1`. It calculates `rax+rbx*4` and gets `0x7ff6aaa13004`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `r12d`. The number is `0xc0200000`. Before, `r12d` held `0x3f800000`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x3f800000` and is now `0xc0200000`. `rip` was `0x7ff6aaa11460` and is now `0x7ff6aaa11464`. The instruction is 4 bytes long (`44 8b 24 98`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6aaa13004` (`Numbers+4`): `00 00 20 c0`. The lowest byte stands first. Reading does not change them. As a number that is `0xc0200000`.

#### Step 24 of 60, line 53: `mov edx, r12d`

*load all bits*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11464 <main.main_Next+11>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11467     <main.main_Next+14>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0xc0200000         3223322624             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0xc0200000`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xc0200000`. `rip` was `0x7ff6aaa11464` and is now `0x7ff6aaa11467`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 60, line 54: `mov r8d, r12d`

*load them again*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11467 <main.main_Next+14>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672      * r8  0xc0200000         3223322624           * rip    0x7ff6aaa1146a     <main.main_Next+17>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0xc0200000         3223322624             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `0xc0200000`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xc0200000`. `rip` was `0x7ff6aaa11467` and is now `0x7ff6aaa1146a`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 60, line 55: `shr r8d, 31`

*keep only the sign*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1146a <main.main_Next+17>:    shr    r8d,0x1f
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672      * r8  0x1                1                    * rip    0x7ff6aaa1146e     <main.main_Next+21>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0xa03              [ CF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0xc0200000         3223322624             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It moves all bits of `r8d` 31 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1100 0000 0010 0000 0000 0000 0000 0000 before = 0xc02000000000 0000 0000 0000 0000 0000 0000 0001 after = 1`
- **Registers:**  `r8` was `0xc0200000` and is now `0x1`. `rip` was `0x7ff6aaa1146a` and is now `0x7ff6aaa1146e`. The instruction is 4 bytes long (`41 c1 e8 1f`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because the last bit that fell out was 1. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 27 of 60, line 56: `mov r9d, r12d`

*load them again*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1146e <main.main_Next+21>:    mov    r9d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x1                1                    * rip    0x7ff6aaa11471     <main.main_Next+24>
  rbx 0x1                1                    * r9  0xc0200000         3223322624             eflags 0xa03              [ CF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0xc0200000         3223322624             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r9d`. The number is `0xc0200000`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0xc0200000`. `rip` was `0x7ff6aaa1146e` and is now `0x7ff6aaa11471`. The instruction is 3 bytes long (`45 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 28 of 60, line 57: `shr r9d, 23`

*move the exponent to the right*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11471 <main.main_Next+24>:    shr    r9d,0x17
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x1                1                    * rip    0x7ff6aaa11475     <main.main_Next+28>
  rbx 0x1                1                    * r9  0x180              384                  * eflags 0xa02              [ IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0xc0200000         3223322624             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It moves all bits of `r9d` 23 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1100 0000 0010 0000 0000 0000 0000 0000 before = 0xc02000000000 0000 0000 0000 0000 0001 1000 0000 after = 384`
- **Registers:**  `r9` was `0xc0200000` and is now `0x180`. `rip` was `0x7ff6aaa11471` and is now `0x7ff6aaa11475`. The instruction is 4 bytes long (`41 c1 e9 17`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 29 of 60, line 58: `and r9d, 0xFF`

*keep its 8 bits*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11475 <main.main_Next+28>:    and    r9d,0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x1                1                    * rip    0x7ff6aaa1147c     <main.main_Next+35>
  rbx 0x1                1                    * r9  0x80               128                  * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0xc0200000         3223322624             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0001 1000 0000 first0000 0000 0000 0000 0000 0000 1111 1111 second0000 0000 0000 0000 0000 0000 1000 0000 result = 128`
- **Registers:**  `r9` was `0x180` and is now `0x80`. `rip` was `0x7ff6aaa11475` and is now `0x7ff6aaa1147c`. The instruction is 7 bytes long (`41 81 e1 ff 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. It was 1 before. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 30 of 60, line 59: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1147c <main.main_Next+35>:    lea    rcx,[rip+0x1b89]        # 0x7ff6aaa1300c <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x1                1                    * rip    0x7ff6aaa11483     <main.main_Next+42>
  rbx 0x1                1                      r9  0x80               128                    eflags 0x202              [ IF ]
* rcx 0x7ff6aaa1300c     140697401372684        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0xc0200000         3223322624             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6aaa1300c` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6aaa1300c`. `rip` was `0x7ff6aaa1147c` and is now `0x7ff6aaa11483`. The instruction is 7 bytes long (`48 8d 0d 89 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 60, line 60: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11483 <main.main_Next+42>:    call   0x7ff6aaa12600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11488     <main.main_Next+47>
  rbx 0x1                1                    * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x00000000c0200000
0x5ffe60:    0x0000000000000001    0x0000000000000080
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6aaa13000` and is now `0x20`. `rcx` was `0x7ff6aaa1300c` and is now `0x5ffda0`. `rdx` was `0xc0200000` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0x80` and is now `0x2042`. `r10` was `0x5ffa6f` and is now `0x5ffa6d`. `rip` was `0x7ff6aaa11483` and is now `0x7ff6aaa11488`. The instruction is 5 bytes long (`e8 78 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 60, line 61: `lea rcx, [Text_Rest]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11488 <main.main_Next+47>:    lea    rcx,[rip+0x1b9b]        # 0x7ff6aaa1302a <Text_Rest>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa1148f     <main.main_Next+54>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff6aaa1302a     140697401372714        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x00000000c0200000
0x5ffe60:    0x0000000000000001    0x0000000000000080
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6aaa1302a` goes into `rcx`. This is the address of `Text_Rest`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6aaa1302a`. `rip` was `0x7ff6aaa11488` and is now `0x7ff6aaa1148f`. The instruction is 7 bytes long (`48 8d 0d 9b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 60, line 62: `mov edx, r12d`

*load all bits*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1148f <main.main_Next+54>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11492     <main.main_Next+57>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6aaa1302a     140697401372714        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0xc0200000         3223322624             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x00000000c0200000
0x5ffe60:    0x0000000000000001    0x0000000000000080
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0xc0200000`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xc0200000`. `rip` was `0x7ff6aaa1148f` and is now `0x7ff6aaa11492`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 60, line 63: `and edx, 0x7FFFFF`

*keep the lowest 23 bits*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11492 <main.main_Next+57>:    and    edx,0x7fffff
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11498     <main.main_Next+63>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6aaa1302a     140697401372714        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x200000           2097152                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x00000000c0200000
0x5ffe60:    0x0000000000000001    0x0000000000000080
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `1100 0000 0010 0000 0000 0000 0000 0000 first0000 0000 0111 1111 1111 1111 1111 1111 second0000 0000 0010 0000 0000 0000 0000 0000 result = 2097152`
- **Registers:**  `rdx` was `0xc0200000` and is now `0x200000`. `rip` was `0x7ff6aaa11492` and is now `0x7ff6aaa11498`. The instruction is 6 bytes long (`81 e2 ff ff 7f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 60, line 64: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11498 <main.main_Next+63>:    call   0x7ff6aaa12600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa1149d     <main.main_Next+68>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6a           6290026                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x20` and is now `0x10`. `rcx` was `0x7ff6aaa1302a` and is now `0x5ffda0`. `rdx` was `0x200000` and is now `0x10000`. `r10` was `0x5ffa6d` and is now `0x5ffa6a`. `rip` was `0x7ff6aaa11498` and is now `0x7ff6aaa1149d`. The instruction is 5 bytes long (`e8 63 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 60, line 65: `inc ebx`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1149d <main.main_Next+68>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa1149f     <main.main_Next+70>
* rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff6aaa1149d` and is now `0x7ff6aaa1149f`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 60, line 66: `cmp ebx, 3`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1149f <main.main_Next+70>:    cmp    ebx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa114a2     <main.main_Next+73>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `3`. Secretly it subtracts: 2 − 3 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6aaa1149f` and is now `0x7ff6aaa114a2`. The instruction is 3 bytes long (`83 fb 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 60, line 67: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6aaa114a2 <main.main_Next+73>:    jl     0x7ff6aaa11459 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11459     <main.main_Next>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6aaa114a2` and is now `0x7ff6aaa11459`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 60, line 51: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11459 <main.main_Next>:    lea    rax,[rip+0x1ba0]        # 0x7ff6aaa13000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6aaa13000     140697401372672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11460     <main.main_Next+7>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc0200000         3223322624             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6aaa13000` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x10` and is now `0x7ff6aaa13000`. `rip` was `0x7ff6aaa11459` and is now `0x7ff6aaa11460`. The instruction is 7 bytes long (`48 8d 05 a0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 60, line 52: `mov r12d, [rax+rbx*4]`

*load the bits, not the number*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11460 <main.main_Next+7>:    mov    r12d,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x7ff6aaa13008
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11464     <main.main_Next+11>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/4xb 0x7ff6aaa13008
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff6aaa13000` and `rbx` holds `2`. It calculates `rax+rbx*4` and gets `0x7ff6aaa13008`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `r12d`. The number is `0x3dcccccd`. Before, `r12d` held `0xc0200000`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xc0200000` and is now `0x3dcccccd`. `rip` was `0x7ff6aaa11460` and is now `0x7ff6aaa11464`. The instruction is 4 bytes long (`44 8b 24 98`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6aaa13008` (`Numbers+8`): `cd cc cc 3d`. The lowest byte stands first. Reading does not change them. As a number that is `0x3dcccccd`.

#### Step 41 of 60, line 53: `mov edx, r12d`

*load all bits*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11464 <main.main_Next+11>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11467     <main.main_Next+14>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
* rdx 0x3dcccccd         1036831949             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0x3dcccccd`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3dcccccd`. `rip` was `0x7ff6aaa11464` and is now `0x7ff6aaa11467`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 60, line 54: `mov r8d, r12d`

*load them again*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11467 <main.main_Next+14>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672      * r8  0x3dcccccd         1036831949           * rip    0x7ff6aaa1146a     <main.main_Next+17>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x3dcccccd         1036831949             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is `0x3dcccccd`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x3dcccccd`. `rip` was `0x7ff6aaa11467` and is now `0x7ff6aaa1146a`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 60, line 55: `shr r8d, 31`

*keep only the sign*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1146a <main.main_Next+17>:    shr    r8d,0x1f
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672      * r8  0x0                0                    * rip    0x7ff6aaa1146e     <main.main_Next+21>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x3dcccccd         1036831949             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It moves all bits of `r8d` 31 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0011 1101 1100 1100 1100 1100 1100 1101 before = 0x3dcccccd0000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `r8` was `0x3dcccccd` and is now `0x0`. `rip` was `0x7ff6aaa1146a` and is now `0x7ff6aaa1146e`. The instruction is 4 bytes long (`41 c1 e8 1f`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 60, line 56: `mov r9d, r12d`

*load them again*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1146e <main.main_Next+21>:    mov    r9d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x0                0                    * rip    0x7ff6aaa11471     <main.main_Next+24>
  rbx 0x2                2                    * r9  0x3dcccccd         1036831949             eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x3dcccccd         1036831949             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r9d`. The number is `0x3dcccccd`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x3dcccccd`. `rip` was `0x7ff6aaa1146e` and is now `0x7ff6aaa11471`. The instruction is 3 bytes long (`45 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 60, line 57: `shr r9d, 23`

*move the exponent to the right*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11471 <main.main_Next+24>:    shr    r9d,0x17
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x0                0                    * rip    0x7ff6aaa11475     <main.main_Next+28>
  rbx 0x2                2                    * r9  0x7b               123                  * eflags 0x207              [ CF PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x3dcccccd         1036831949             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It moves all bits of `r9d` 23 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0011 1101 1100 1100 1100 1100 1100 1101 before = 0x3dcccccd0000 0000 0000 0000 0000 0000 0111 1011 after = 123`
- **Registers:**  `r9` was `0x3dcccccd` and is now `0x7b`. `rip` was `0x7ff6aaa11471` and is now `0x7ff6aaa11475`. The instruction is 4 bytes long (`41 c1 e9 17`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 60, line 58: `and r9d, 0xFF`

*keep its 8 bits*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11475 <main.main_Next+28>:    and    r9d,0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x0                0                    * rip    0x7ff6aaa1147c     <main.main_Next+35>
  rbx 0x2                2                      r9  0x7b               123                  * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x3dcccccd         1036831949             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0111 1011 first0000 0000 0000 0000 0000 0000 1111 1111 second0000 0000 0000 0000 0000 0000 0111 1011 result = 123`
- **Registers:**  `rip` was `0x7ff6aaa11475` and is now `0x7ff6aaa1147c`. The instruction is 7 bytes long (`41 81 e1 ff 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 60, line 59: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1147c <main.main_Next+35>:    lea    rcx,[rip+0x1b89]        # 0x7ff6aaa1300c <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6aaa13000     140697401372672        r8  0x0                0                    * rip    0x7ff6aaa11483     <main.main_Next+42>
  rbx 0x2                2                      r9  0x7b               123                    eflags 0x206              [ PF IF ]
* rcx 0x7ff6aaa1300c     140697401372684        r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x3dcccccd         1036831949             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x0000000000200000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6aaa1300c` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6aaa1300c`. `rip` was `0x7ff6aaa1147c` and is now `0x7ff6aaa11483`. The instruction is 7 bytes long (`48 8d 0d 89 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 60, line 60: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11483 <main.main_Next+42>:    call   0x7ff6aaa12600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11488     <main.main_Next+47>
  rbx 0x2                2                    * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x000000003dcccccd
0x5ffe60:    0x0000000000000000    0x000000000000007b
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6aaa13000` and is now `0x20`. `rcx` was `0x7ff6aaa1300c` and is now `0x5ffda0`. `rdx` was `0x3dcccccd` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x7b` and is now `0x2042`. `r10` was `0x5ffa6a` and is now `0x5ffa6d`. `rip` was `0x7ff6aaa11483` and is now `0x7ff6aaa11488`. The instruction is 5 bytes long (`e8 78 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 60, line 61: `lea rcx, [Text_Rest]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11488 <main.main_Next+47>:    lea    rcx,[rip+0x1b9b]        # 0x7ff6aaa1302a <Text_Rest>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa1148f     <main.main_Next+54>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff6aaa1302a     140697401372714        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x000000003dcccccd
0x5ffe60:    0x0000000000000000    0x000000000000007b
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6aaa1302a` goes into `rcx`. This is the address of `Text_Rest`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6aaa1302a`. `rip` was `0x7ff6aaa11488` and is now `0x7ff6aaa1148f`. The instruction is 7 bytes long (`48 8d 0d 9b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 60, line 62: `mov edx, r12d`

*load all bits*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1148f <main.main_Next+54>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11492     <main.main_Next+57>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff6aaa1302a     140697401372714        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x3dcccccd         1036831949             r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x000000003dcccccd
0x5ffe60:    0x0000000000000000    0x000000000000007b
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `0x3dcccccd`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3dcccccd`. `rip` was `0x7ff6aaa1148f` and is now `0x7ff6aaa11492`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 60, line 63: `and edx, 0x7FFFFF`

*keep the lowest 23 bits*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11492 <main.main_Next+57>:    and    edx,0x7fffff
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa11498     <main.main_Next+63>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff6aaa1302a     140697401372714        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x4ccccd           5033165                r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x000000003dcccccd
0x5ffe60:    0x0000000000000000    0x000000000000007b
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0011 1101 1100 1100 1100 1100 1100 1101 first0000 0000 0111 1111 1111 1111 1111 1111 second0000 0000 0100 1100 1100 1100 1100 1101 result = 5033165`
- **Registers:**  `rdx` was `0x3dcccccd` and is now `0x4ccccd`. `rip` was `0x7ff6aaa11492` and is now `0x7ff6aaa11498`. The instruction is 6 bytes long (`81 e2 ff ff 7f 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 60, line 64: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6aaa11498 <main.main_Next+63>:    call   0x7ff6aaa12600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa1149d     <main.main_Next+68>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6a           6290026                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x00000000004ccccd
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x20` and is now `0x10`. `rcx` was `0x7ff6aaa1302a` and is now `0x5ffda0`. `rdx` was `0x4ccccd` and is now `0x10000`. `r10` was `0x5ffa6d` and is now `0x5ffa6a`. `rip` was `0x7ff6aaa11498` and is now `0x7ff6aaa1149d`. The instruction is 5 bytes long (`e8 63 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 60, line 65: `inc ebx`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1149d <main.main_Next+68>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa1149f     <main.main_Next+70>
* rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x00000000004ccccd
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x7ff6aaa1149d` and is now `0x7ff6aaa1149f`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 60, line 66: `cmp ebx, 3`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6aaa1149f <main.main_Next+70>:    cmp    ebx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa114a2     <main.main_Next+73>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x00000000004ccccd
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `3`. Secretly it subtracts: 3 − 3 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6aaa1149f` and is now `0x7ff6aaa114a2`. The instruction is 3 bytes long (`83 fb 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 60, line 67: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6aaa114a2 <main.main_Next+73>:    jl     0x7ff6aaa11459 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa114a4     <main.main_Pop_Regi…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x00000000004ccccd
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6aaa114a2` and is now `0x7ff6aaa114a4`. The instruction is 2 bytes long (`7c b5`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 60, line 69: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6aaa114a4 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa114a6     <main.main_Pop_Regi…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6aaa17040    0x00000000004ccccd
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 16 (in hex `0x10`).
- **Registers:**  `rax` was `0x10` and is now `0x0`. `rip` was `0x7ff6aaa114a4` and is now `0x7ff6aaa114a6`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 60, line 70: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6aaa114a6 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa114aa     <main.main_Pop_Regi…
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3dcccccd         1036831949             ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6aaa17040
0x5ffe88:    0x00007ff6aaa110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6aaa114b0    0x00000000005ffedc
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff6aaa114a6` and is now `0x7ff6aaa114aa`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 58 of 60, line 71: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6aaa114aa <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa114ac     <main.main_Pop_Regi…
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6aaa17040    0x00007ff6aaa110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6aaa114b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x3dcccccd` and is now `0x1`. `rip` was `0x7ff6aaa114aa` and is now `0x7ff6aaa114ac`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 59 of 60, line 72: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6aaa114ac <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa114ad     <main.main_Pop_Regi…
* rbx 0x7ff6aaa17040     140697401389120        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6aaa110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6aaa114b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6aaa17040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x3` and is now `0x7ff6aaa17040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6aaa114ac` and is now `0x7ff6aaa114ad`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 a1 aa f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 60 of 60, line 73: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6aaa114ad <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6aaa110c9     <__tmainCRTStartup+…
  rbx 0x7ff6aaa17040     140697401389120        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6a           6290026                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6adf50           7003984                es     0x2b               43
  rbp 0x7ff6aaa17048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6aded0           7003856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6aaa114b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/57xb 0x7ff6aaa13000
0x7ff6aaa13000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x20    0xc0
0x7ff6aaa13008 <__data_start__+8>:    0xcd    0xcc    0xcc    0x3d    0x25    0x30    0x38    0x58
0x7ff6aaa13010 <Text+4>:    0x20    0x20    0x73    0x69    0x67    0x6e    0x20    0x25
0x7ff6aaa13018 <Text+12>:    0x64    0x20    0x20    0x65    0x78    0x70    0x6f    0x6e
0x7ff6aaa13020 <Text+20>:    0x65    0x6e    0x74    0x20    0x25    0x33    0x64    0x20
0x7ff6aaa13028 <Text+28>:    0x20    0x00    0x66    0x72    0x61    0x63    0x74    0x69
0x7ff6aaa13030 <Text_Rest+6>:    0x6f    0x6e    0x20    0x25    0x30    0x36    0x58    0x0a
0x7ff6aaa13038 <Text_Rest+14>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6aaa110c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6aaa114ad` and is now `0x7ff6aaa110c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 a1 aa f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `divide.asm`: the source code

```nasm
;
; FILE: divide.asm
;
; DESCRIPTION:
; Calculates with numbers that have a point.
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
Width:
  dd        7.5                                                 ; width of a room
Height:
  dd        2.0                                                 ; height of a room
Text:
  db        "%.2f times %.2f is %.2f", 10, 0                    ; first line
Text_Root:
  db        "the root of %.2f is %.4f", 10, 0                   ; second line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Area:
  resd      1                                                   ; the product
Root:
  resd      1                                                   ; the square root

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies and calculates a square root.
;
; @details printf only takes numbers with 64 bits.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  movss     xmm0, [Width]                                       ; load the first number
  mulss     xmm0, [Height]                                      ; multiply by the second one
  movss     [Area], xmm0                                        ; keep the product
  cvtss2sd  xmm1, [Width]                                       ; load the width
  movq      rdx, xmm1                                           ; Windows wants a copy
  cvtss2sd  xmm2, [Height]                                      ; load the height
  movq      r8, xmm2                                            ; Windows wants a copy
  cvtss2sd  xmm3, [Area]                                        ; load the product
  movq      r9, xmm3                                            ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  sqrtss    xmm0, [Area]                                        ; calculate the square root
  movss     [Root], xmm0                                        ; keep it
  cvtss2sd  xmm1, [Area]                                        ; load the product
  movq      rdx, xmm1                                           ; Windows wants a copy
  cvtss2sd  xmm2, [Root]                                        ; load the root
  movq      r8, xmm2                                            ; Windows wants a copy
  lea       rcx, [Text_Root]                                    ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                               | **What it does**                                             |
| -------- | -------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                          | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                        | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                          | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                        | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Width:`                               | A name for the memory that follows. In the code, `Width` is the address of its first byte, and `[Width]` is what lies there. |
| 24       | `dd 7.5`                               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 25       | `Height:`                              | A name for the memory that follows. In the code, `Height` is the address of its first byte, and `[Height]` is what lies there. |
| 26       | `dd 2.0`                               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                                | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "%.2f times %.2f is %.2f", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Root:`                           | A name for the memory that follows. In the code, `Text_Root` is the address of its first byte, and `[Text_Root]` is what lies there. |
| 30       | `db "the root of %.2f is %.4f", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 36       | `section .bss`                         | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 37       | `Area:`                                | A name for the memory that follows. In the code, `Area` is the address of its first byte, and `[Area]` is what lies there. |
| 38       | `resd 1`                               | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 39       | `Root:`                                | A name for the memory that follows. In the code, `Root` is the address of its first byte, and `[Root]` is what lies there. |
| 40       | `resd 1`                               | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 46       | `section .text`                        | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 56       | `main:`                                | The function `main` begins here. What it does: Multiplies and calculates a square root. |
| 57       | `.main_Push_Registers:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 58       | `sub rsp, 40`                          | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 59       | `movss xmm0, [Width]`                  | It reads a float (4 bytes) from the memory at the place that is called `Width` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 60       | `mulss xmm0, [Height]`                 | It multiplies `xmm0` by the number in memory at the place that is called `Height`. These are floats. The result stays in `xmm0`. No flag changes. |
| 61       | `movss [Area], xmm0`                   | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Area`. No flag changes. |
| 62       | `cvtss2sd xmm1, [Width]`               | It makes a double from the float: it takes the number in memory at the place that is called `Width` and puts the result into `xmm1`. No flag changes. |
| 63       | `movq rdx, xmm1`                       | It copies 64 bits from `xmm1` into `rdx`, just as they are. Nothing is converted. No flag changes. |
| 64       | `cvtss2sd xmm2, [Height]`              | It makes a double from the float: it takes the number in memory at the place that is called `Height` and puts the result into `xmm2`. No flag changes. |
| 65       | `movq r8, xmm2`                        | It copies 64 bits from `xmm2` into `r8`, just as they are. Nothing is converted. No flag changes. |
| 66       | `cvtss2sd xmm3, [Area]`                | It makes a double from the float: it takes the number in memory at the place that is called `Area` and puts the result into `xmm3`. No flag changes. |
| 67       | `movq r9, xmm3`                        | It copies 64 bits from `xmm3` into `r9`, just as they are. Nothing is converted. No flag changes. |
| 68       | `lea rcx, [Text]`                      | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `call printf`                          | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 70       | `sqrtss xmm0, [Area]`                  | It calculates the square root of the number in memory at the place that is called `Area` and puts it into `xmm0`. No flag changes. |
| 71       | `movss [Root], xmm0`                   | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Root`. No flag changes. |
| 72       | `cvtss2sd xmm1, [Area]`                | It makes a double from the float: it takes the number in memory at the place that is called `Area` and puts the result into `xmm1`. No flag changes. |
| 73       | `movq rdx, xmm1`                       | It copies 64 bits from `xmm1` into `rdx`, just as they are. Nothing is converted. No flag changes. |
| 74       | `cvtss2sd xmm2, [Root]`                | It makes a double from the float: it takes the number in memory at the place that is called `Root` and puts the result into `xmm2`. No flag changes. |
| 75       | `movq r8, xmm2`                        | It copies 64 bits from `xmm2` into `r8`, just as they are. Nothing is converted. No flag changes. |
| 76       | `lea rcx, [Text_Root]`                 | It works out the address of `Text_Root` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `call printf`                          | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 78       | `.main_Pop_Registers:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 79       | `xor eax, eax`                         | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 80       | `add rsp, 40`                          | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 81       | `ret`                                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `divide` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK059
PS> nasm -f win64 divide.asm
PS> gcc divide.obj -o divide.exe
PS> gdb -q .\divide.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff71eb01450 in main ()
(gdb) x/i $rip
=> 0x7ff71eb01450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 59 divide
```

#### Step 1 of 23, line 58: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff71eb01450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff71eb07190     140699348529552        r8  0x71b8f0           7452912              * rip    0x7ff71eb01454     <main+4>
  rbx 0x7ff71eb07050     140699348529232        r9  0x71b578           7452024                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9c3b0872b698     171777358739096        cs     0x33               51
  rdx 0x718640           7439936                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff71eb07050
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff71eb01450` and is now `0x7ff71eb01454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 23, line 59: `movss xmm0, [Width]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff71eb01454 <main+4>:    movss  xmm0,DWORD PTR [rip+0x1ba4]        # 0x7ff71eb03000 <__data_start__>
(gdb) x/4xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ff71eb07190     140699348529552        r8  0x71b8f0           7452912              * rip    0x7ff71eb0145c     <main+12>
  rbx 0x7ff71eb07050     140699348529232        r9  0x71b578           7452024                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9c3b0872b698     171777358739096        cs     0x33               51
  rdx 0x718640           7439936                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff71eb07050
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x40f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x40f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40f00000, 0x0, 0x0, 0x0}, v2_double = {0x40f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x40f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x40f00000, 0x0}, uint128 = 0x40f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff71eb03000`. That is the place that we call `Width`. It copies one float, 4 bytes, from the memory at `[Width]` into `xmm0`. The number is 7.5. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff71eb01454` and is now `0x7ff71eb0145c`. The instruction is 8 bytes long (`f3 0f 10 05 a4 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71eb03000` (`Width`): `00 00 f0 40`. The lowest byte stands first. Reading does not change them. As a float that is 7.5.

#### Step 3 of 23, line 60: `mulss xmm0, [Height]`

*multiply by the second one*

```text
(gdb) x/i $rip
=> 0x7ff71eb0145c <main+12>:    mulss  xmm0,DWORD PTR [rip+0x1ba0]        # 0x7ff71eb03004 <Height>
(gdb) x/4xb 0x7ff71eb03004
0x7ff71eb03004 <Height>:    0x00    0x00    0x00    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ff71eb07190     140699348529552        r8  0x71b8f0           7452912              * rip    0x7ff71eb01464     <main+20>
  rbx 0x7ff71eb07050     140699348529232        r9  0x71b578           7452024                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9c3b0872b698     171777358739096        cs     0x33               51
  rdx 0x718640           7439936                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff71eb07050
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff71eb03004
0x7ff71eb03004 <Height>:    0x00    0x00    0x00    0x40
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x0, 0x0, 0x0}, v2_double = {0x41700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x0, 0x0, 0x0}, v2_int64 = {0x41700000, 0x0}, uint128 = 0x41700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff71eb03004`. That is the place that we call `Height`. It calculates with the lowest float of each register: 7.5 × 2 = 15. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff71eb0145c` and is now `0x7ff71eb01464`. The instruction is 8 bytes long (`f3 0f 59 05 a0 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71eb03004` (`Height`): `00 00 00 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.

#### Step 4 of 23, line 61: `movss [Area], xmm0`

*keep the product*

```text
(gdb) x/i $rip
=> 0x7ff71eb01464 <main+20>:    movss  DWORD PTR [rip+0x5bc4],xmm0        # 0x7ff71eb07030 <Area>
(gdb) x/4xb 0x7ff71eb07030
0x7ff71eb07030 <Area>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff71eb07190     140699348529552        r8  0x71b8f0           7452912              * rip    0x7ff71eb0146c     <main+28>
  rbx 0x7ff71eb07050     140699348529232        r9  0x71b578           7452024                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9c3b0872b698     171777358739096        cs     0x33               51
  rdx 0x718640           7439936                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff71eb07050
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff71eb07030
0x7ff71eb07030 <Area>:    0x00    0x00    0x70    0x41
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x0, 0x0, 0x0}, v2_double = {0x41700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x0, 0x0, 0x0}, v2_int64 = {0x41700000, 0x0}, uint128 = 0x41700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff71eb07030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Area]`. The number is 15.
- **Registers:**  `rip` was `0x7ff71eb01464` and is now `0x7ff71eb0146c`. The instruction is 8 bytes long (`f3 0f 11 05 c4 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff71eb07030` were `00 00 00 00` and are now `00 00 70 41`. The lowest byte stands first. As a float that is 15.

#### Step 5 of 23, line 62: `cvtss2sd xmm1, [Width]`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff71eb0146c <main+28>:    cvtss2sd xmm1,DWORD PTR [rip+0x1b8c]        # 0x7ff71eb03000 <__data_start__>
(gdb) x/4xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ff71eb07190     140699348529552        r8  0x71b8f0           7452912              * rip    0x7ff71eb01474     <main+36>
  rbx 0x7ff71eb07050     140699348529232        r9  0x71b578           7452024                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9c3b0872b698     171777358739096        cs     0x33               51
  rdx 0x718640           7439936                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff71eb07050
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x401e, 0x505c, 0x6275, 0x696c, 0x5c63}, v8_half = {0x0, 0x0, 0x0, 0x401e, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_float = {0x0, 0x401e0000, 0x6275505c, 0x5c63696c}, v2_double = {0x401e000000000000, 0x5c63696c6275505c}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x1e, 0x40, 0x5c, 0x50, 0x75, 0x62, 0x6c, 0x69, 0x63, 0x5c}, v8_int16 = {0x0, 0x0, 0x0, 0x401e, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_int32 = {0x0, 0x401e0000, 0x6275505c, 0x5c63696c}, v2_int64 = {0x401e000000000000, 0x5c63696c6275505c}, uint128 = 0x5c63696c6275505c401e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff71eb03000`. That is the place that we call `Width`. It makes a double (8 bytes) from the float 7.5. The result is 7.5. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff71eb0146c` and is now `0x7ff71eb01474`. The instruction is 8 bytes long (`f3 0f 5a 0d 8c 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71eb03000` (`Width`): `00 00 f0 40`. The lowest byte stands first. Reading does not change them. As a float that is 7.5.

#### Step 6 of 23, line 63: `movq rdx, xmm1`

*Windows wants a copy*

```text
(gdb) x/i $rip
=> 0x7ff71eb01474 <main+36>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff71eb07190     140699348529552        r8  0x71b8f0           7452912              * rip    0x7ff71eb01479     <main+41>
  rbx 0x7ff71eb07050     140699348529232        r9  0x71b578           7452024                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9c3b0872b698     171777358739096        cs     0x33               51
* rdx 0x401e000000000000 4620130267728707584    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff71eb07050
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x401e, 0x505c, 0x6275, 0x696c, 0x5c63}, v8_half = {0x0, 0x0, 0x0, 0x401e, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_float = {0x0, 0x401e0000, 0x6275505c, 0x5c63696c}, v2_double = {0x401e000000000000, 0x5c63696c6275505c}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x1e, 0x40, 0x5c, 0x50, 0x75, 0x62, 0x6c, 0x69, 0x63, 0x5c}, v8_int16 = {0x0, 0x0, 0x0, 0x401e, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_int32 = {0x0, 0x401e0000, 0x6275505c, 0x5c63696c}, v2_int64 = {0x401e000000000000, 0x5c63696c6275505c}, uint128 = 0x5c63696c6275505c401e000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x401e000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x718640` and is now `0x401e000000000000`. `rip` was `0x7ff71eb01474` and is now `0x7ff71eb01479`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 23, line 64: `cvtss2sd xmm2, [Height]`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff71eb01479 <main+41>:    cvtss2sd xmm2,DWORD PTR [rip+0x1b83]        # 0x7ff71eb03004 <Height>
(gdb) x/4xb 0x7ff71eb03004
0x7ff71eb03004 <Height>:    0x00    0x00    0x00    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ff71eb07190     140699348529552        r8  0x71b8f0           7452912              * rip    0x7ff71eb01481     <main+49>
  rbx 0x7ff71eb07050     140699348529232        r9  0x71b578           7452024                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9c3b0872b698     171777358739096        cs     0x33               51
  rdx 0x401e000000000000 4620130267728707584    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff71eb07050
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x7ff71eb03004
0x7ff71eb03004 <Height>:    0x00    0x00    0x00    0x40
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40000000, 0x0, 0x0}, v2_double = {0x4000000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40000000, 0x0, 0x0}, v2_int64 = {0x4000000000000000, 0x0}, uint128 = 0x4000000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff71eb03004`. That is the place that we call `Height`. It makes a double (8 bytes) from the float 2. The result is 2. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff71eb01479` and is now `0x7ff71eb01481`. The instruction is 8 bytes long (`f3 0f 5a 15 83 1b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71eb03004` (`Height`): `00 00 00 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.

#### Step 8 of 23, line 65: `movq r8, xmm2`

*Windows wants a copy*

```text
(gdb) x/i $rip
=> 0x7ff71eb01481 <main+49>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff71eb07190     140699348529552      * r8  0x4000000000000000 4611686018427387904  * rip    0x7ff71eb01486     <main+54>
  rbx 0x7ff71eb07050     140699348529232        r9  0x71b578           7452024                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x9c3b0872b698     171777358739096        cs     0x33               51
  rdx 0x401e000000000000 4620130267728707584    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x718640           7439936                es     0x2b               43
  rbp 0x7ff71eb07058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7185d0           7439824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff71eb07050
0x5ffe80:    0x0000000000000001    0x00007ff71eb010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/59xb 0x7ff71eb03000
0x7ff71eb03000 <__data_start__>:    0x00    0x00    0xf0    0x40    0x00    0x00    0x00    0x40
0x7ff71eb03008 <Text>:    0x25    0x2e    0x32    0x66    0x20    0x74    0x69    0x6d
0x7ff71eb03010 <Text+8>:    0x65    0x73    0x20    0x25    0x2e    0x32    0x66    0x20
0x7ff71eb03018 <Text+16>:    0x69    0x73    0x20    0x25    0x2e    0x32    0x66    0x0a
0x7ff71eb03020 <Text+24>:    0x00    0x74    0x68    0x65    0x20    0x72    0x6f    0x6f
0x7ff71eb03028 <Text_Root+7>:    0x74    0x20    0x6f    0x66    0x20    0x25    0x2e    0x32
0x7ff71eb03030 <Text_Root+15>:    0x66    0x20    0x69    0x73    0x20    0x25    0x2e    0x34
0x7ff71eb03038 <Text_Root+23>:    0x66    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40000000, 0x0, 0x0}, v2_double = {0x4000000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40000000, 0x0, 0x0}, v2_int64 = {0x4000000000000000, 0x0}, uint128 = 0x4000000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4000000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x71b8f0` and is now `0x4000000000000000`. `rip` was `0x7ff71eb01481` and is now `0x7ff71eb01486`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 8 of the 23 steps of `divide`.** You find all of them in the extra book [43-floats.pdf](../textbook/steps/43-floats.pdf).

The other steps follow in [Week 60a](../WEEK060/WEEK060a.md).

---

## More Programs

The extra book [43-floats.pdf](../textbook/steps/43-floats.pdf) shows the steps of the other programs of this chapter, too: `average` (29), `broken` (10), `fall` (108), `far` (20), `fixed` (11), `order` (11).

[Back to Week 59](WEEK059.md)
