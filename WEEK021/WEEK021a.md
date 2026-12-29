# Week 21a: Every Line and Every Step in GDB

This is the second notebook of [Week 21](WEEK021.md), *Flags: ZF, SF, CF and OF and How They Are Made*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `flags.asm`: the source code

```nasm
;
; FILE: flags.asm
;
; DESCRIPTION:
; Shows four flags after additions of bytes.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PAIRS                         equ 5                             ; number of additions

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Pairs:
  db        1, 2                                                ; nothing special
  db        200, 100                                            ; too large without a sign
  db        100, 100                                            ; too large with a sign
  db        251, 5                                              ; the result is 0
  db        128, 128                                            ; everything at once
Text_Sum:
  db        "%3d + %3d = %3d", 0                                ; line for the numbers
Text_Flags:
  db        "   CF %d  ZF %d", 0                                ; line for two flags
Text_More:
  db        "  SF %d  OF %d", 10, 0                             ; line for two more

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Flags:
  resb      4                                                   ; one byte for each flag

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds pairs of bytes and shows the flags.
;
; @details The flags are stored right after the addition, because the next one changes them.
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
  lea       rbx, [Pairs]                                        ; load address of the first pair
  mov       r12d, PAIRS                                         ; load the number of pairs
.main_Add:
  mov       al, [rbx]                                           ; load the first number
  add       al, [rbx+1]                                         ; add the second one
  setc      [Flags]                                             ; store the carry flag
  setz      [Flags+1]                                           ; store the zero flag
  sets      [Flags+2]                                           ; store the sign flag
  seto      [Flags+3]                                           ; store the overflow flag
  movzx     r13d, al                                            ; keep the sum
.main_Show:
  lea       rcx, [Text_Sum]                                     ; load address of the line
  movzx     edx, byte [rbx]                                     ; load the first number
  movzx     r8d, byte [rbx+1]                                   ; load the second number
  mov       r9d, r13d                                           ; load the sum
  call      printf                                              ; show it
  lea       rcx, [Text_Flags]                                   ; load address of the line
  movzx     edx, byte [Flags]                                   ; load the carry flag
  movzx     r8d, byte [Flags+1]                                 ; load the zero flag
  call      printf                                              ; show it
  lea       rcx, [Text_More]                                    ; load address of the line
  movzx     edx, byte [Flags+2]                                 ; load the sign flag
  movzx     r8d, byte [Flags+3]                                 ; load the overflow flag
  call      printf                                              ; show it
  add       rbx, 2                                              ; go to the next pair
  dec       r12d                                                ; count down
  jnz       .main_Add                                           ; repeat for all pairs
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                    | **What it does**                                             |
| -------- | --------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`               | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`             | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `PAIRS equ 5`               | It gives a number a name: `PAIRS` means `5` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Pairs:`                    | A name for the memory that follows. In the code, `Pairs` is the address of its first byte, and `[Pairs]` is what lies there. |
| 26       | `db 1, 2`                   | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 27       | `db 200, 100`               | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 28       | `db 100, 100`               | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 29       | `db 251, 5`                 | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 30       | `db 128, 128`               | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 31       | `Text_Sum:`                 | A name for the memory that follows. In the code, `Text_Sum` is the address of its first byte, and `[Text_Sum]` is what lies there. |
| 32       | `db "%3d + %3d = %3d", 0`   | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Text_Flags:`               | A name for the memory that follows. In the code, `Text_Flags` is the address of its first byte, and `[Text_Flags]` is what lies there. |
| 34       | `db " CF %d ZF %d", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 35       | `Text_More:`                | A name for the memory that follows. In the code, `Text_More` is the address of its first byte, and `[Text_More]` is what lies there. |
| 36       | `db " SF %d OF %d", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 42       | `section .bss`              | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 43       | `Flags:`                    | A name for the memory that follows. In the code, `Flags` is the address of its first byte, and `[Flags]` is what lies there. |
| 44       | `resb 4`                    | It reserves room in memory: `4` times 1 byte. It is 0 when the program starts. |
| 50       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `main:`                     | The function `main` begins here. What it does: Adds pairs of bytes and shows the flags. |
| 61       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 62       | `push rbx`                  | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `push r12`                  | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 64       | `push r13`                  | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 65       | `sub rsp, 32`               | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 66       | `lea rbx, [Pairs]`          | It works out the address of `Pairs` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `mov r12d, PAIRS`           | It puts the number `PAIRS` (that is 5) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 68       | `.main_Add:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Add`. |
| 69       | `mov al, [rbx]`             | It goes to the memory at the address in `rbx`, reads 1 byte and copies them into `al`. The memory keeps its number. The old number in `al` is gone. No flag changes. |
| 70       | `add al, [rbx+1]`           | It adds the number in memory at the address in `rbx` plus 1 to `al` (1 byte). The sum stays in `al`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 71       | `setc [Flags]`              | It writes 1 into the memory at the place that is called `Flags` if there was a carry (CF is 1), and 0 if not. No flag changes. |
| 72       | `setz [Flags+1]`            | It writes 1 into the memory at the address of `Flags` plus 1 if the result was 0 (ZF is 1), and 0 if not. No flag changes. |
| 73       | `sets [Flags+2]`            | It writes 1 into the memory at the address of `Flags` plus 2 if the result was below 0 (SF is 1), and 0 if not. No flag changes. |
| 74       | `seto [Flags+3]`            | It writes 1 into the memory at the address of `Flags` plus 3 if the result did not fit with a sign (OF is 1), and 0 if not. No flag changes. |
| 75       | `movzx r13d, al`            | It copies the number in `al` (1 byte) into the larger register `r13d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 76       | `.main_Show:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 77       | `lea rcx, [Text_Sum]`       | It works out the address of `Text_Sum` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 78       | `movzx edx, byte [rbx]`     | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 79       | `movzx r8d, byte [rbx+1]`   | It copies the number in memory at the address in `rbx` plus 1 (1 byte) into the larger register `r8d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 80       | `mov r9d, r13d`             | It copies the number in `r13d` into `r9d`. `r13d` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 81       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 82       | `lea rcx, [Text_Flags]`     | It works out the address of `Text_Flags` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `movzx edx, byte [Flags]`   | It copies the number in memory at the place that is called `Flags` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 84       | `movzx r8d, byte [Flags+1]` | It copies the number in memory at the address of `Flags` plus 1 (1 byte) into the larger register `r8d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 85       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 86       | `lea rcx, [Text_More]`      | It works out the address of `Text_More` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `movzx edx, byte [Flags+2]` | It copies the number in memory at the address of `Flags` plus 2 (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 88       | `movzx r8d, byte [Flags+3]` | It copies the number in memory at the address of `Flags` plus 3 (1 byte) into the larger register `r8d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 89       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 90       | `add rbx, 2`                | It adds the number 2 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 91       | `dec r12d`                  | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 92       | `jnz .main_Add`             | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Add`. If no, it simply goes on with the next line. |
| 93       | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 94       | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 95       | `add rsp, 32`               | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 96       | `pop r13`                   | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 97       | `pop r12`                   | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 98       | `pop rbx`                   | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 99       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `flags` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK021
PS> nasm -f win64 flags.asm
PS> gcc flags.obj -o flags.exe
PS> gdb -q .\flags.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7edf31450 in main ()
(gdb) x/i $rip
=> 0x7ff7edf31450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 21 flags
```

#### Step 1 of 127, line 62: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7edf31450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37190     140702825804176        r8  0x8071a0           8417696              * rip    0x7ff7edf31451     <main+1>
  rbx 0x7ff7edf37050     140702825803856        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7edf314f0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7edf37050` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7edf31450` and is now `0x7ff7edf31451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `50 70 f3 ed f7 7f 00 00`. As a number that is `0x7ff7edf37050`.

#### Step 2 of 127, line 63: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7edf31451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37190     140702825804176        r8  0x8071a0           8417696              * rip    0x7ff7edf31453     <main+3>
  rbx 0x7ff7edf37050     140702825803856        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7edf37050
0x5ffe88:    0x00007ff7edf310c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7edf314f0    0x00000000005ffedc
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7edf31451` and is now `0x7ff7edf31453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 127, line 64: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7edf31453 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37190     140702825804176        r8  0x8071a0           8417696              * rip    0x7ff7edf31455     <main+5>
  rbx 0x7ff7edf37050     140702825803856        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7edf314f0
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 8380112 (in hex `0x7fded0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff7edf31453` and is now `0x7ff7edf31455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `d0 de 7f 00 00 00 00 00`. As a number that is 8380112 (in hex `0x7fded0`).

#### Step 4 of 127, line 65: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7edf31455 <main+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37190     140702825804176        r8  0x8071a0           8417696              * rip    0x7ff7edf31459     <main+9>
  rbx 0x7ff7edf37050     140702825803856        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `rsp` held 6291056 (in hex `0x5ffe70`). The processor calculates 6291056 − 32 = 6291024 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe50`. `rip` was `0x7ff7edf31455` and is now `0x7ff7edf31459`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 127, line 66: `lea rbx, [Pairs]`

*load address of the first pair*

```text
(gdb) x/i $rip
=> 0x7ff7edf31459 <main+9>:    lea    rbx,[rip+0x1ba0]        # 0x7ff7edf33000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37190     140702825804176        r8  0x8071a0           8417696              * rip    0x7ff7edf31460     <main+16>
* rbx 0x7ff7edf33000     140702825787392        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf33000` goes into `rbx`. This is the address of `Pairs`.
- **Registers:**  `rbx` was `0x7ff7edf37050` and is now `0x7ff7edf33000`. `rip` was `0x7ff7edf31459` and is now `0x7ff7edf31460`. The instruction is 7 bytes long (`48 8d 1d a0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 127, line 67: `mov r12d, PAIRS`

*load the number of pairs*

```text
(gdb) x/i $rip
=> 0x7ff7edf31460 <main+16>:    mov    r12d,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37190     140702825804176        r8  0x8071a0           8417696              * rip    0x7ff7edf31466     <main.main_Add>
  rbx 0x7ff7edf33000     140702825787392        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It puts the number `5` into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x5`. `rip` was `0x7ff7edf31460` and is now `0x7ff7edf31466`. The instruction is 6 bytes long (`41 bc 05 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 127, line 69: `mov al, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31466 <main.main_Add>:    mov    al,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x7ff7edf37101     140702825804033        r8  0x8071a0           8417696              * rip    0x7ff7edf31468     <main.main_Add+2>
  rbx 0x7ff7edf33000     140702825787392        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33000`. That is the address: `0x7ff7edf33000`. That is the place that we call `Pairs`. It copies 1 byte from the memory at `[rbx]` into `al`. The number is `1`. Before, `al` held `0x90` (with a sign that is -112). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `al` is only 1 byte of `rax`. The other bytes of `rax` stay as they were.
- **Registers:**  `rax` was `0x7ff7edf37190` and is now `0x7ff7edf37101`. `rip` was `0x7ff7edf31466` and is now `0x7ff7edf31468`. The instruction is 2 bytes long (`8a 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33000` (`Pairs`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 8 of 127, line 70: `add al, [rbx+1]`

*add the second one*

```text
(gdb) x/i $rip
=> 0x7ff7edf31468 <main.main_Add+2>:    add    al,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff7edf33001
0x7ff7edf33001 <__data_start__+1>:    0x02
(gdb) stepi
(gdb) info registers
* rax 0x7ff7edf37103     140702825804035        r8  0x8071a0           8417696              * rip    0x7ff7edf3146b     <main.main_Add+5>
  rbx 0x7ff7edf33000     140702825787392        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33001
0x7ff7edf33001 <__data_start__+1>:    0x02
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33000`. It calculates `rbx+0x1` and gets `0x7ff7edf33001`. That is the place that we call `Pairs+1`. `al` held `1`. The memory at `[rbx+1]` holds `2`. The processor calculates 1 + 2 = 3 and puts the result into `al`.
- **Registers:**  `rax` was `0x7ff7edf37101` and is now `0x7ff7edf37103`. `rip` was `0x7ff7edf31468` and is now `0x7ff7edf3146b`. The instruction is 3 bytes long (`02 43 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33001` (`Pairs+1`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 9 of 127, line 71: `setc [Flags]`

*store the carry flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf3146b <main.main_Add+5>:    setb   BYTE PTR [rip+0x5bbe]        # 0x7ff7edf37030 <Flags>
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37103     140702825804035        r8  0x8071a0           8417696              * rip    0x7ff7edf31472     <main.main_Add+12>
  rbx 0x7ff7edf33000     140702825787392        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37030`. It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. The answer is no, so the memory at `[Flags]` becomes 0.
- **Registers:**  `rip` was `0x7ff7edf3146b` and is now `0x7ff7edf31472`. The instruction is 7 bytes long (`0f 92 05 be 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff7edf37030`: `00`. The same bytes stood there before, so nothing looks different.

#### Step 10 of 127, line 72: `setz [Flags+1]`

*store the zero flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31472 <main.main_Add+12>:    sete   BYTE PTR [rip+0x5bb8]        # 0x7ff7edf37031 <Flags+1>
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37103     140702825804035        r8  0x8071a0           8417696              * rip    0x7ff7edf31479     <main.main_Add+19>
  rbx 0x7ff7edf33000     140702825787392        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37031`. It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so the memory at `[Flags+1]` becomes 0.
- **Registers:**  `rip` was `0x7ff7edf31472` and is now `0x7ff7edf31479`. The instruction is 7 bytes long (`0f 94 05 b8 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff7edf37031`: `00`. The same bytes stood there before, so nothing looks different.

#### Step 11 of 127, line 73: `sets [Flags+2]`

*store the sign flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31479 <main.main_Add+19>:    sets   BYTE PTR [rip+0x5bb2]        # 0x7ff7edf37032 <Flags+2>
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37103     140702825804035        r8  0x8071a0           8417696              * rip    0x7ff7edf31480     <main.main_Add+26>
  rbx 0x7ff7edf33000     140702825787392        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37032`. It asks the flags: is it true that the result was below 0? That is so when SF is 1. The answer is no, so the memory at `[Flags+2]` becomes 0.
- **Registers:**  `rip` was `0x7ff7edf31479` and is now `0x7ff7edf31480`. The instruction is 7 bytes long (`0f 98 05 b2 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff7edf37032`: `00`. The same bytes stood there before, so nothing looks different.

#### Step 12 of 127, line 74: `seto [Flags+3]`

*store the overflow flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31480 <main.main_Add+26>:    seto   BYTE PTR [rip+0x5bac]        # 0x7ff7edf37033 <Flags+3>
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37103     140702825804035        r8  0x8071a0           8417696              * rip    0x7ff7edf31487     <main.main_Add+33>
  rbx 0x7ff7edf33000     140702825787392        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37033`. It asks the flags: is it true that the result did not fit with a sign? That is so when OF is 1. The answer is no, so the memory at `[Flags+3]` becomes 0.
- **Registers:**  `rip` was `0x7ff7edf31480` and is now `0x7ff7edf31487`. The instruction is 7 bytes long (`0f 90 05 ac 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff7edf37033`: `00`. The same bytes stood there before, so nothing looks different.

#### Step 13 of 127, line 75: `movzx r13d, al`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x7ff7edf31487 <main.main_Add+33>:    movzx  r13d,al
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37103     140702825804035        r8  0x8071a0           8417696              * rip    0x7ff7edf3148b     <main.main_Show>
  rbx 0x7ff7edf33000     140702825787392        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It takes the small number `3` from `al` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `3`.
- **Registers:**  `r13` was `0x7fded0` and is now `0x3`. `rip` was `0x7ff7edf31487` and is now `0x7ff7edf3148b`. The instruction is 4 bytes long (`44 0f b6 e8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 127, line 77: `lea rcx, [Text_Sum]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf3148b <main.main_Show>:    lea    rcx,[rip+0x1b78]        # 0x7ff7edf3300a <Text_Sum>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37103     140702825804035        r8  0x8071a0           8417696              * rip    0x7ff7edf31492     <main.main_Show+7>
  rbx 0x7ff7edf33000     140702825787392        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
* rcx 0x7ff7edf3300a     140702825787402        r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3300a` goes into `rcx`. This is the address of `Text_Sum`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7edf3300a`. `rip` was `0x7ff7edf3148b` and is now `0x7ff7edf31492`. The instruction is 7 bytes long (`48 8d 0d 78 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 127, line 78: `movzx edx, byte [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31492 <main.main_Show+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37103     140702825804035        r8  0x8071a0           8417696              * rip    0x7ff7edf31495     <main.main_Show+10>
  rbx 0x7ff7edf33000     140702825787392        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33000`. That is the address: `0x7ff7edf33000`. That is the place that we call `Pairs`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rdx` was `0x7fded0` and is now `0x1`. `rip` was `0x7ff7edf31492` and is now `0x7ff7edf31495`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33000` (`Pairs`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 16 of 127, line 79: `movzx r8d, byte [rbx+1]`

*load the second number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31495 <main.main_Show+10>:    movzx  r8d,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff7edf33001
0x7ff7edf33001 <__data_start__+1>:    0x02
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37103     140702825804035      * r8  0x2                2                    * rip    0x7ff7edf3149a     <main.main_Show+15>
  rbx 0x7ff7edf33000     140702825787392        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33001
0x7ff7edf33001 <__data_start__+1>:    0x02
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33000`. It calculates `rbx+0x1` and gets `0x7ff7edf33001`. That is the place that we call `Pairs+1`. It takes the small number `2` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `r8` was `0x8071a0` and is now `0x2`. `rip` was `0x7ff7edf31495` and is now `0x7ff7edf3149a`. The instruction is 5 bytes long (`44 0f b6 43 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33001` (`Pairs+1`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 17 of 127, line 80: `mov r9d, r13d`

*load the sum*

```text
(gdb) x/i $rip
=> 0x7ff7edf3149a <main.main_Show+15>:    mov    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff7edf37103     140702825804035        r8  0x2                2                    * rip    0x7ff7edf3149d     <main.main_Show+18>
  rbx 0x7ff7edf33000     140702825787392      * r9  0x3                3                      eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x3d7c472cdef5     67603979362037         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r9d`. The number is `3`. Before, `r9d` held `0x803698`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x803698` and is now `0x3`. `rip` was `0x7ff7edf3149a` and is now `0x7ff7edf3149d`. The instruction is 3 bytes long (`45 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 127, line 81: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf3149d <main.main_Show+18>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314a2     <main.main_Show+23>
  rbx 0x7ff7edf33000     140702825787392      * r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000002    0x0000000000000003
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7edf37103` and is now `0xf`. `rcx` was `0x7ff7edf3300a` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x2` and is now `0x7ffffffffffffffc`. `r9` was `0x3` and is now `0x5ff840`. `r10` was `0x3d7c472cdef5` and is now `0x5ffa6f`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff7edf3149d` and is now `0x7ff7edf314a2`. The instruction is 5 bytes long (`e8 9e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 127, line 82: `lea rcx, [Text_Flags]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf314a2 <main.main_Show+23>:    lea    rcx,[rip+0x1b71]        # 0x7ff7edf3301a <Text_Flags>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314a9     <main.main_Show+30>
  rbx 0x7ff7edf33000     140702825787392        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000002    0x0000000000000003
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3301a` goes into `rcx`. This is the address of `Text_Flags`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3301a`. `rip` was `0x7ff7edf314a2` and is now `0x7ff7edf314a9`. The instruction is 7 bytes long (`48 8d 0d 71 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 127, line 83: `movzx edx, byte [Flags]`

*load the carry flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314a9 <main.main_Show+30>:    movzx  edx,BYTE PTR [rip+0x5b80]        # 0x7ff7edf37030 <Flags>
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314b0     <main.main_Show+37>
  rbx 0x7ff7edf33000     140702825787392        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000002    0x0000000000000003
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37030`. It takes the small number `0` from the memory at `[Flags]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7edf314a9` and is now `0x7ff7edf314b0`. The instruction is 7 bytes long (`0f b6 15 80 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37030`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 21 of 127, line 84: `movzx r8d, byte [Flags+1]`

*load the zero flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314b0 <main.main_Show+37>:    movzx  r8d,BYTE PTR [rip+0x5b79]        # 0x7ff7edf37031 <Flags+1>
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xf                15                   * r8  0x0                0                    * rip    0x7ff7edf314b8     <main.main_Show+45>
  rbx 0x7ff7edf33000     140702825787392        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000002    0x0000000000000003
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37031`. It takes the small number `0` from the memory at `[Flags+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff7edf314b0` and is now `0x7ff7edf314b8`. The instruction is 8 bytes long (`44 0f b6 05 79 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37031`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 22 of 127, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf314b8 <main.main_Show+45>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314bd     <main.main_Show+50>
  rbx 0x7ff7edf33000     140702825787392        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf` and is now `0xd`. `rcx` was `0x7ff7edf3301a` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff7edf314b8` and is now `0x7ff7edf314bd`. The instruction is 5 bytes long (`e8 83 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 127, line 86: `lea rcx, [Text_More]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf314bd <main.main_Show+50>:    lea    rcx,[rip+0x1b66]        # 0x7ff7edf3302a <Text_More>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314c4     <main.main_Show+57>
  rbx 0x7ff7edf33000     140702825787392        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3302a` goes into `rcx`. This is the address of `Text_More`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3302a`. `rip` was `0x7ff7edf314bd` and is now `0x7ff7edf314c4`. The instruction is 7 bytes long (`48 8d 0d 66 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 127, line 87: `movzx edx, byte [Flags+2]`

*load the sign flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314c4 <main.main_Show+57>:    movzx  edx,BYTE PTR [rip+0x5b67]        # 0x7ff7edf37032 <Flags+2>
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314cb     <main.main_Show+64>
  rbx 0x7ff7edf33000     140702825787392        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37032`. It takes the small number `0` from the memory at `[Flags+2]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7edf314c4` and is now `0x7ff7edf314cb`. The instruction is 7 bytes long (`0f b6 15 67 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37032`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 25 of 127, line 88: `movzx r8d, byte [Flags+3]`

*load the overflow flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314cb <main.main_Show+64>:    movzx  r8d,BYTE PTR [rip+0x5b60]        # 0x7ff7edf37033 <Flags+3>
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                   * r8  0x0                0                    * rip    0x7ff7edf314d3     <main.main_Show+72>
  rbx 0x7ff7edf33000     140702825787392        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37033`. It takes the small number `0` from the memory at `[Flags+3]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff7edf314cb` and is now `0x7ff7edf314d3`. The instruction is 8 bytes long (`44 0f b6 05 60 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37033`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 26 of 127, line 89: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf314d3 <main.main_Show+72>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314d8     <main.main_Show+77>
  rbx 0x7ff7edf33000     140702825787392      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7edf3302a` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x5ff840` and is now `0x2042`. `rip` was `0x7ff7edf314d3` and is now `0x7ff7edf314d8`. The instruction is 5 bytes long (`e8 68 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 127, line 90: `add rbx, 2`

*go to the next pair*

```text
(gdb) x/i $rip
=> 0x7ff7edf314d8 <main.main_Show+77>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314dc     <main.main_Show+81>
* rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7edf33000`. The processor calculates 0x7ff7edf33000 + 2 = 0x7ff7edf33002 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7edf33000` and is now `0x7ff7edf33002`. `rip` was `0x7ff7edf314d8` and is now `0x7ff7edf314dc`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 127, line 91: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff7edf314dc <main.main_Show+81>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314df     <main.main_Show+84>
  rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `r12d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r12` was `0x5` and is now `0x4`. `rip` was `0x7ff7edf314dc` and is now `0x7ff7edf314df`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 127, line 92: `jnz .main_Add`

*repeat for all pairs*

```text
(gdb) x/i $rip
=> 0x7ff7edf314df <main.main_Show+84>:    jne    0x7ff7edf31466 <main.main_Add>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31466     <main.main_Add>
  rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Add`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7edf314df` and is now `0x7ff7edf31466`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 127, line 69: `mov al, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31466 <main.main_Add>:    mov    al,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7edf33002
0x7ff7edf33002 <__data_start__+2>:    0xc8
(gdb) stepi
(gdb) info registers
* rax 0xc8               200                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31468     <main.main_Add+2>
  rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33002
0x7ff7edf33002 <__data_start__+2>:    0xc8
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33002`. That is the address: `0x7ff7edf33002`. That is the place that we call `Pairs+2`. It copies 1 byte from the memory at `[rbx]` into `al`. The number is `0xc8` (with a sign that is -56). Before, `al` held 13 (in hex `0xd`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `al` is only 1 byte of `rax`. The other bytes of `rax` stay as they were.
- **Registers:**  `rax` was `0xd` and is now `0xc8`. `rip` was `0x7ff7edf31466` and is now `0x7ff7edf31468`. The instruction is 2 bytes long (`8a 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33002` (`Pairs+2`): `c8`. The lowest byte stands first. Reading does not change them.

#### Step 31 of 127, line 70: `add al, [rbx+1]`

*add the second one*

```text
(gdb) x/i $rip
=> 0x7ff7edf31468 <main.main_Add+2>:    add    al,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff7edf33003
0x7ff7edf33003 <__data_start__+3>:    0x64
(gdb) stepi
(gdb) info registers
* rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf3146b     <main.main_Add+5>
  rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                 * eflags 0x203              [ CF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33003
0x7ff7edf33003 <__data_start__+3>:    0x64
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33002`. It calculates `rbx+0x1` and gets `0x7ff7edf33003`. That is the place that we call `Pairs+3`. `al` held `0xc8` (with a sign that is -56). The memory at `[rbx+1]` holds 100 (in hex `0x64`). The processor calculates -56 + 100 = 44 and puts the result into `al`.
- **Registers:**  `rax` was `0xc8` and is now `0x2c`. `rip` was `0x7ff7edf31468` and is now `0x7ff7edf3146b`. The instruction is 3 bytes long (`02 43 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33003` (`Pairs+3`): `64`. The lowest byte stands first. Reading does not change them.

#### Step 32 of 127, line 71: `setc [Flags]`

*store the carry flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf3146b <main.main_Add+5>:    setb   BYTE PTR [rip+0x5bbe]        # 0x7ff7edf37030 <Flags>
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31472     <main.main_Add+12>
  rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37030`. It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. The answer is yes, so the memory at `[Flags]` becomes 1.
- **Registers:**  `rip` was `0x7ff7edf3146b` and is now `0x7ff7edf31472`. The instruction is 7 bytes long (`0f 92 05 be 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7edf37030` were `00` and are now `01`. The lowest byte stands first.

#### Step 33 of 127, line 72: `setz [Flags+1]`

*store the zero flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31472 <main.main_Add+12>:    sete   BYTE PTR [rip+0x5bb8]        # 0x7ff7edf37031 <Flags+1>
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31479     <main.main_Add+19>
  rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37031`. It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so the memory at `[Flags+1]` becomes 0.
- **Registers:**  `rip` was `0x7ff7edf31472` and is now `0x7ff7edf31479`. The instruction is 7 bytes long (`0f 94 05 b8 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff7edf37031`: `00`. The same bytes stood there before, so nothing looks different.

#### Step 34 of 127, line 73: `sets [Flags+2]`

*store the sign flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31479 <main.main_Add+19>:    sets   BYTE PTR [rip+0x5bb2]        # 0x7ff7edf37032 <Flags+2>
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31480     <main.main_Add+26>
  rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37032`. It asks the flags: is it true that the result was below 0? That is so when SF is 1. The answer is no, so the memory at `[Flags+2]` becomes 0.
- **Registers:**  `rip` was `0x7ff7edf31479` and is now `0x7ff7edf31480`. The instruction is 7 bytes long (`0f 98 05 b2 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff7edf37032`: `00`. The same bytes stood there before, so nothing looks different.

#### Step 35 of 127, line 74: `seto [Flags+3]`

*store the overflow flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31480 <main.main_Add+26>:    seto   BYTE PTR [rip+0x5bac]        # 0x7ff7edf37033 <Flags+3>
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31487     <main.main_Add+33>
  rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37033`. It asks the flags: is it true that the result did not fit with a sign? That is so when OF is 1. The answer is no, so the memory at `[Flags+3]` becomes 0.
- **Registers:**  `rip` was `0x7ff7edf31480` and is now `0x7ff7edf31487`. The instruction is 7 bytes long (`0f 90 05 ac 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff7edf37033`: `00`. The same bytes stood there before, so nothing looks different.

#### Step 36 of 127, line 75: `movzx r13d, al`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x7ff7edf31487 <main.main_Add+33>:    movzx  r13d,al
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf3148b     <main.main_Show>
  rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It takes the small number 44 (in hex `0x2c`) from `al` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is 44 (in hex `0x2c`).
- **Registers:**  `r13` was `0x3` and is now `0x2c`. `rip` was `0x7ff7edf31487` and is now `0x7ff7edf3148b`. The instruction is 4 bytes long (`44 0f b6 e8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 127, line 77: `lea rcx, [Text_Sum]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf3148b <main.main_Show>:    lea    rcx,[rip+0x1b78]        # 0x7ff7edf3300a <Text_Sum>
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31492     <main.main_Show+7>
  rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
* rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3300a` goes into `rcx`. This is the address of `Text_Sum`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3300a`. `rip` was `0x7ff7edf3148b` and is now `0x7ff7edf31492`. The instruction is 7 bytes long (`48 8d 0d 78 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 127, line 78: `movzx edx, byte [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31492 <main.main_Show+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7edf33002
0x7ff7edf33002 <__data_start__+2>:    0xc8
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31495     <main.main_Show+10>
  rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0xc8               200                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33002
0x7ff7edf33002 <__data_start__+2>:    0xc8
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33002`. That is the address: `0x7ff7edf33002`. That is the place that we call `Pairs+2`. It takes the small number `0xc8` (with a sign that is -56) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 200 (in hex `0xc8`).
- **Registers:**  `rdx` was `0x10000` and is now `0xc8`. `rip` was `0x7ff7edf31492` and is now `0x7ff7edf31495`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33002` (`Pairs+2`): `c8`. The lowest byte stands first. Reading does not change them.

#### Step 39 of 127, line 79: `movzx r8d, byte [rbx+1]`

*load the second number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31495 <main.main_Show+10>:    movzx  r8d,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff7edf33003
0x7ff7edf33003 <__data_start__+3>:    0x64
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                   * r8  0x64               100                  * rip    0x7ff7edf3149a     <main.main_Show+15>
  rbx 0x7ff7edf33002     140702825787394        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33003
0x7ff7edf33003 <__data_start__+3>:    0x64
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33002`. It calculates `rbx+0x1` and gets `0x7ff7edf33003`. That is the place that we call `Pairs+3`. It takes the small number 100 (in hex `0x64`) from the memory at `[rbx+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is 100 (in hex `0x64`).
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x64`. `rip` was `0x7ff7edf31495` and is now `0x7ff7edf3149a`. The instruction is 5 bytes long (`44 0f b6 43 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33003` (`Pairs+3`): `64`. The lowest byte stands first. Reading does not change them.

#### Step 40 of 127, line 80: `mov r9d, r13d`

*load the sum*

```text
(gdb) x/i $rip
=> 0x7ff7edf3149a <main.main_Show+15>:    mov    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r8  0x64               100                  * rip    0x7ff7edf3149d     <main.main_Show+18>
  rbx 0x7ff7edf33002     140702825787394      * r9  0x2c               44                     eflags 0x203              [ CF IF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0xc8               200                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r9d`. The number is 44 (in hex `0x2c`). Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x2c`. `rip` was `0x7ff7edf3149a` and is now `0x7ff7edf3149d`. The instruction is 3 bytes long (`45 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 127, line 81: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf3149d <main.main_Show+18>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314a2     <main.main_Show+23>
  rbx 0x7ff7edf33002     140702825787394      * r9  0x5ff840           6289472              * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x00000000000000c8
0x5ffe60:    0x0000000000000064    0x000000000000002c
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2c` and is now `0xf`. `rcx` was `0x7ff7edf3300a` and is now `0x5ffda0`. `rdx` was `0xc8` and is now `0x10000`. `r8` was `0x64` and is now `0x7ffffffffffffffc`. `r9` was `0x2c` and is now `0x5ff840`. `r10` was `0x5ffa6f` and is now `0x5ffa6e`. `rip` was `0x7ff7edf3149d` and is now `0x7ff7edf314a2`. The instruction is 5 bytes long (`e8 9e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 127, line 82: `lea rcx, [Text_Flags]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf314a2 <main.main_Show+23>:    lea    rcx,[rip+0x1b71]        # 0x7ff7edf3301a <Text_Flags>
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314a9     <main.main_Show+30>
  rbx 0x7ff7edf33002     140702825787394        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x00000000000000c8
0x5ffe60:    0x0000000000000064    0x000000000000002c
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3301a` goes into `rcx`. This is the address of `Text_Flags`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3301a`. `rip` was `0x7ff7edf314a2` and is now `0x7ff7edf314a9`. The instruction is 7 bytes long (`48 8d 0d 71 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 127, line 83: `movzx edx, byte [Flags]`

*load the carry flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314a9 <main.main_Show+30>:    movzx  edx,BYTE PTR [rip+0x5b80]        # 0x7ff7edf37030 <Flags>
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314b0     <main.main_Show+37>
  rbx 0x7ff7edf33002     140702825787394        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6e           6290030                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x00000000000000c8
0x5ffe60:    0x0000000000000064    0x000000000000002c
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37030`. It takes the small number `1` from the memory at `[Flags]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7edf314a9` and is now `0x7ff7edf314b0`. The instruction is 7 bytes long (`0f b6 15 80 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37030`: `01`. The lowest byte stands first. Reading does not change them.

#### Step 44 of 127, line 84: `movzx r8d, byte [Flags+1]`

*load the zero flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314b0 <main.main_Show+37>:    movzx  r8d,BYTE PTR [rip+0x5b79]        # 0x7ff7edf37031 <Flags+1>
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xf                15                   * r8  0x0                0                    * rip    0x7ff7edf314b8     <main.main_Show+45>
  rbx 0x7ff7edf33002     140702825787394        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3301a     140702825787418        r10 0x5ffa6e           6290030                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x00000000000000c8
0x5ffe60:    0x0000000000000064    0x000000000000002c
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37031`. It takes the small number `0` from the memory at `[Flags+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff7edf314b0` and is now `0x7ff7edf314b8`. The instruction is 8 bytes long (`44 0f b6 05 79 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37031`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 45 of 127, line 85: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf314b8 <main.main_Show+45>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314bd     <main.main_Show+50>
  rbx 0x7ff7edf33002     140702825787394        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf` and is now `0xd`. `rcx` was `0x7ff7edf3301a` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa6e` and is now `0x5ffa6f`. `rip` was `0x7ff7edf314b8` and is now `0x7ff7edf314bd`. The instruction is 5 bytes long (`e8 83 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 127, line 86: `lea rcx, [Text_More]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf314bd <main.main_Show+50>:    lea    rcx,[rip+0x1b66]        # 0x7ff7edf3302a <Text_More>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314c4     <main.main_Show+57>
  rbx 0x7ff7edf33002     140702825787394        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
* rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3302a` goes into `rcx`. This is the address of `Text_More`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3302a`. `rip` was `0x7ff7edf314bd` and is now `0x7ff7edf314c4`. The instruction is 7 bytes long (`48 8d 0d 66 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 127, line 87: `movzx edx, byte [Flags+2]`

*load the sign flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314c4 <main.main_Show+57>:    movzx  edx,BYTE PTR [rip+0x5b67]        # 0x7ff7edf37032 <Flags+2>
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314cb     <main.main_Show+64>
  rbx 0x7ff7edf33002     140702825787394        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37032`. It takes the small number `0` from the memory at `[Flags+2]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7edf314c4` and is now `0x7ff7edf314cb`. The instruction is 7 bytes long (`0f b6 15 67 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37032`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 48 of 127, line 88: `movzx r8d, byte [Flags+3]`

*load the overflow flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf314cb <main.main_Show+64>:    movzx  r8d,BYTE PTR [rip+0x5b60]        # 0x7ff7edf37033 <Flags+3>
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                   * r8  0x0                0                    * rip    0x7ff7edf314d3     <main.main_Show+72>
  rbx 0x7ff7edf33002     140702825787394        r9  0x5ff840           6289472                eflags 0x206              [ PF IF ]
  rcx 0x7ff7edf3302a     140702825787434        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000001
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37033`. It takes the small number `0` from the memory at `[Flags+3]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff7edf314cb` and is now `0x7ff7edf314d3`. The instruction is 8 bytes long (`44 0f b6 05 60 5b 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf37033`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 49 of 127, line 89: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7edf314d3 <main.main_Show+72>:    call   0x7ff7edf32640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314d8     <main.main_Show+77>
  rbx 0x7ff7edf33002     140702825787394      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7edf3302a` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x5ff840` and is now `0x2042`. `rip` was `0x7ff7edf314d3` and is now `0x7ff7edf314d8`. The instruction is 5 bytes long (`e8 68 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 127, line 90: `add rbx, 2`

*go to the next pair*

```text
(gdb) x/i $rip
=> 0x7ff7edf314d8 <main.main_Show+77>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314dc     <main.main_Show+81>
* rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7edf33002`. The processor calculates 0x7ff7edf33002 + 2 = 0x7ff7edf33004 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7edf33002` and is now `0x7ff7edf33004`. `rip` was `0x7ff7edf314d8` and is now `0x7ff7edf314dc`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 127, line 91: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff7edf314dc <main.main_Show+81>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf314df     <main.main_Show+84>
  rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x7ff7edf314dc` and is now `0x7ff7edf314df`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 127, line 92: `jnz .main_Add`

*repeat for all pairs*

```text
(gdb) x/i $rip
=> 0x7ff7edf314df <main.main_Show+84>:    jne    0x7ff7edf31466 <main.main_Add>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31466     <main.main_Add>
  rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Add`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7edf314df` and is now `0x7ff7edf31466`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 127, line 69: `mov al, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31466 <main.main_Add>:    mov    al,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7edf33004
0x7ff7edf33004 <__data_start__+4>:    0x64
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31468     <main.main_Add+2>
  rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33004
0x7ff7edf33004 <__data_start__+4>:    0x64
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33004`. That is the address: `0x7ff7edf33004`. That is the place that we call `Pairs+4`. It copies 1 byte from the memory at `[rbx]` into `al`. The number is 100 (in hex `0x64`). Before, `al` held 13 (in hex `0xd`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `al` is only 1 byte of `rax`. The other bytes of `rax` stay as they were.
- **Registers:**  `rax` was `0xd` and is now `0x64`. `rip` was `0x7ff7edf31466` and is now `0x7ff7edf31468`. The instruction is 2 bytes long (`8a 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7edf33004` (`Pairs+4`): `64`. The lowest byte stands first. Reading does not change them.

#### Step 54 of 127, line 70: `add al, [rbx+1]`

*add the second one*

```text
(gdb) x/i $rip
=> 0x7ff7edf31468 <main.main_Add+2>:    add    al,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff7edf33005
0x7ff7edf33005 <__data_start__+5>:    0x64
(gdb) stepi
(gdb) info registers
* rax 0xc8               200                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf3146b     <main.main_Add+5>
  rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                 * eflags 0xa82              [ SF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33005
0x7ff7edf33005 <__data_start__+5>:    0x64
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33004`. It calculates `rbx+0x1` and gets `0x7ff7edf33005`. That is the place that we call `Pairs+5`. `al` held 100 (in hex `0x64`). The memory at `[rbx+1]` holds 100 (in hex `0x64`). The processor calculates 100 + 100 = -56 and puts the result into `al`.
- **Registers:**  `rax` was `0x64` and is now `0xc8`. `rip` was `0x7ff7edf31468` and is now `0x7ff7edf3146b`. The instruction is 3 bytes long (`02 43 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 1, because with a sign the result did not fit. It was 0 before. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x7ff7edf33005` (`Pairs+5`): `64`. The lowest byte stands first. Reading does not change them.

#### Step 55 of 127, line 71: `setc [Flags]`

*store the carry flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf3146b <main.main_Add+5>:    setb   BYTE PTR [rip+0x5bbe]        # 0x7ff7edf37030 <Flags>
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31472     <main.main_Add+12>
  rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                   eflags 0xa82              [ SF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37030
0x7ff7edf37030 <Flags>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37030`. It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. The answer is no, so the memory at `[Flags]` becomes 0.
- **Registers:**  `rip` was `0x7ff7edf3146b` and is now `0x7ff7edf31472`. The instruction is 7 bytes long (`0f 92 05 be 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** The bytes at `0x7ff7edf37030` were `01` and are now `00`. The lowest byte stands first.

#### Step 56 of 127, line 72: `setz [Flags+1]`

*store the zero flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31472 <main.main_Add+12>:    sete   BYTE PTR [rip+0x5bb8]        # 0x7ff7edf37031 <Flags+1>
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31479     <main.main_Add+19>
  rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                   eflags 0xa82              [ SF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37031
0x7ff7edf37031 <Flags+1>:    0x00
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37031`. It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so the memory at `[Flags+1]` becomes 0.
- **Registers:**  `rip` was `0x7ff7edf31472` and is now `0x7ff7edf31479`. The instruction is 7 bytes long (`0f 94 05 b8 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** The step writes to the bytes at `0x7ff7edf37031`: `00`. The same bytes stood there before, so nothing looks different.

#### Step 57 of 127, line 73: `sets [Flags+2]`

*store the sign flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31479 <main.main_Add+19>:    sets   BYTE PTR [rip+0x5bb2]        # 0x7ff7edf37032 <Flags+2>
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31480     <main.main_Add+26>
  rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                   eflags 0xa82              [ SF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37032
0x7ff7edf37032 <Flags+2>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37032`. It asks the flags: is it true that the result was below 0? That is so when SF is 1. The answer is yes, so the memory at `[Flags+2]` becomes 1.
- **Registers:**  `rip` was `0x7ff7edf31479` and is now `0x7ff7edf31480`. The instruction is 7 bytes long (`0f 98 05 b2 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** The bytes at `0x7ff7edf37032` were `00` and are now `01`. The lowest byte stands first.

#### Step 58 of 127, line 74: `seto [Flags+3]`

*store the overflow flag*

```text
(gdb) x/i $rip
=> 0x7ff7edf31480 <main.main_Add+26>:    seto   BYTE PTR [rip+0x5bac]        # 0x7ff7edf37033 <Flags+3>
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31487     <main.main_Add+33>
  rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                   eflags 0xa82              [ SF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2c               44                     es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf37033
0x7ff7edf37033 <Flags+3>:    0x01
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7edf37033`. It asks the flags: is it true that the result did not fit with a sign? That is so when OF is 1. The answer is yes, so the memory at `[Flags+3]` becomes 1.
- **Registers:**  `rip` was `0x7ff7edf31480` and is now `0x7ff7edf31487`. The instruction is 7 bytes long (`0f 90 05 ac 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** The bytes at `0x7ff7edf37033` were `00` and are now `01`. The lowest byte stands first.

#### Step 59 of 127, line 75: `movzx r13d, al`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x7ff7edf31487 <main.main_Add+33>:    movzx  r13d,al
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf3148b     <main.main_Show>
  rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                   eflags 0xa82              [ SF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** It takes the small number `0xc8` (with a sign that is -56) from `al` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is 200 (in hex `0xc8`).
- **Registers:**  `r13` was `0x2c` and is now `0xc8`. `rip` was `0x7ff7edf31487` and is now `0x7ff7edf3148b`. The instruction is 4 bytes long (`44 0f b6 e8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 60 of 127, line 77: `lea rcx, [Text_Sum]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7edf3148b <main.main_Show>:    lea    rcx,[rip+0x1b78]        # 0x7ff7edf3300a <Text_Sum>
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31492     <main.main_Show+7>
  rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                   eflags 0xa82              [ SF IF OF ]
* rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7edf3300a` goes into `rcx`. This is the address of `Text_Sum`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7edf3300a`. `rip` was `0x7ff7edf3148b` and is now `0x7ff7edf31492`. The instruction is 7 bytes long (`48 8d 0d 78 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 61 of 127, line 78: `movzx edx, byte [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7edf31492 <main.main_Show+7>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff7edf33004
0x7ff7edf33004 <__data_start__+4>:    0x64
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7edf31495     <main.main_Show+10>
  rbx 0x7ff7edf33004     140702825787396        r9  0x2042             8258                   eflags 0xa82              [ SF IF OF ]
  rcx 0x7ff7edf3300a     140702825787402        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x64               100                    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xc8               200                    es     0x2b               43
  rbp 0x7ff7edf37058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7edf37050    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000005ff840
0x5ffe70:    0x00000000007fded0    0x0000000000000001
0x5ffe80:    0x00007ff7edf37050    0x00007ff7edf310c9
(gdb) x/1xb 0x7ff7edf33004
0x7ff7edf33004 <__data_start__+4>:    0x64
(gdb) x/58xb 0x7ff7edf33000
0x7ff7edf33000 <__data_start__>:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x7ff7edf33008 <__data_start__+8>:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x7ff7edf33010 <Text_Sum+6>:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x7ff7edf33018 <Text_Sum+14>:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x7ff7edf33020 <Text_Flags+6>:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x7ff7edf33028 <Text_Flags+14>:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x7ff7edf33030 <Text_More+6>:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x7ff7edf33038 <Text_More+14>:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7edf33004`. That is the address: `0x7ff7edf33004`. That is the place that we call `Pairs+4`. It takes the small number 100 (in hex `0x64`) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 100 (in hex `0x64`).
- **Registers:**  `rdx` was `0x10000` and is now `0x64`. `rip` was `0x7ff7edf31492` and is now `0x7ff7edf31495`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** The step reads the bytes at `0x7ff7edf33004` (`Pairs+4`): `64`. The lowest byte stands first. Reading does not change them.

**This page shows the steps 1 to 61 of the 127 steps of `flags`.** You find all of them in the extra book [17-flags.pdf](../textbook/steps/17-flags.pdf).

The other steps follow in [Week 22a](../WEEK022/WEEK022a.md).

---

## More Programs

The extra book [17-flags.pdf](../textbook/steps/17-flags.pdf) shows the steps of the other programs of this chapter, too: `answer` (6), `broken` (5), `defeated` (15), `fixed` (5), `gaps` (5), `order` (5).

[Back to Week 21](WEEK021.md)
