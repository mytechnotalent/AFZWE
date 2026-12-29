# Week 8a: Every Line and Every Step in GDB

This is the second notebook of [Week 8](WEEK008.md), *Registers and the Clock: How a Loop of Gates Remembers a Bit*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `latch.asm`: the source code

```nasm
;
; FILE: latch.asm
;
; DESCRIPTION:
; One bit of memory, built from NAND gates.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

STEPS                         equ 4                             ; number of steps

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Inputs:
  db        1, 1                                                ; data 1, write on
  db        0, 0                                                ; data 0, write off
  db        0, 1                                                ; data 0, write on
  db        1, 0                                                ; data 1, write off
Text:
  db        "data %d  write %d  kept %d", 10, 0                 ; line for one step

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Works like a NAND gate.
;
; @details The result is 0 only if both inputs are 1.
;
; @param   eax  first bit
; @param   ecx  second bit
; @retval  eax  result
;
Nand:
.Nand_Start:
  and       eax, ecx                                            ; 1 only if both are 1
  xor       eax, 1                                              ; turn it around
  ret                                                           ; return to caller

;
; @brief   Writes to a bit and reads it back.
;
; @details r13d is the kept bit, r14d is its opposite. Each of them holds the other one.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  push      r15                                                 ; push r15 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Inputs]                                       ; load address of the inputs
  mov       r12d, STEPS                                         ; load the number of steps
  xor       r13d, r13d                                          ; the kept bit is 0
  mov       r14d, 1                                             ; its opposite is 1
.main_Set:
  movzx     eax, byte [rbx]                                     ; load data
  movzx     ecx, byte [rbx+1]                                   ; load write
  call      Nand                                                ; 0 only if a 1 must be written
  mov       r15d, eax                                           ; keep it
  movzx     eax, byte [rbx]                                     ; load data
  xor       eax, 1                                              ; turn it around
  call      Nand                                                ; 0 only if a 0 must be written
  mov       edx, eax                                            ; keep it
.main_Loop:
  mov       eax, r15d                                           ; load the signal for 1
  mov       ecx, r14d                                           ; load the opposite bit
  call      Nand                                                ; first gate of the loop
  mov       r13d, eax                                           ; it is the kept bit
  mov       ecx, edx                                            ; load the signal for 0
  call      Nand                                                ; second gate of the loop
  mov       r14d, eax                                           ; it is the opposite bit
  mov       eax, r15d                                           ; load the signal for 1
  mov       ecx, r14d                                           ; load the new opposite bit
  call      Nand                                                ; the first gate sees the change
  mov       r13d, eax                                           ; now the bit is calm
.main_Show:
  lea       rcx, [Text]                                         ; load address of the line
  movzx     r8d, byte [rbx+1]                                   ; load write
  movzx     edx, byte [rbx]                                     ; load data
  mov       r9d, r13d                                           ; load the kept bit
  call      printf                                              ; show them
  add       rbx, 2                                              ; go to the next step
  dec       r12d                                                ; count down
  jnz       .main_Set                                           ; repeat for all steps
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                               | **What it does**                                             |
| -------- | -------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                          | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                        | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                          | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `STEPS equ 4`                          | It gives a number a name: `STEPS` means `4` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                        | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Inputs:`                              | A name for the memory that follows. In the code, `Inputs` is the address of its first byte, and `[Inputs]` is what lies there. |
| 26       | `db 1, 1`                              | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 27       | `db 0, 0`                              | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 28       | `db 0, 1`                              | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 29       | `db 1, 0`                              | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 30       | `Text:`                                | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 31       | `db "data %d write %d kept %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                        | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `Nand:`                                | The function `Nand` begins here. What it does: Works like a NAND gate. |
| 49       | `.Nand_Start:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Nand_Start`. |
| 50       | `and eax, ecx`                         | It keeps the bits of `eax` where the number in `ecx` also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 51       | `xor eax, 1`                           | It turns every bit of `eax` around where the number 1 has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 52       | `ret`                                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 62       | `main:`                                | The function `main` begins here. What it does: Writes to a bit and reads it back. |
| 63       | `.main_Push_Registers:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 64       | `push rbx`                             | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 65       | `push r12`                             | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 66       | `push r13`                             | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 67       | `push r14`                             | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 68       | `push r15`                             | It puts the number in `r15` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 69       | `sub rsp, 32`                          | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 70       | `lea rbx, [Inputs]`                    | It works out the address of `Inputs` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `mov r12d, STEPS`                      | It puts the number `STEPS` (that is 4) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 72       | `xor r13d, r13d`                       | It compares `r13d` with itself, bit by bit. Equal bits give 0, so `r13d` becomes 0. This is the short way to write 0 into a register. Writing to `r13d` sets the upper half of `r13` to 0. ZF becomes 1. |
| 73       | `mov r14d, 1`                          | It puts the number 1 into `r14d`. The old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 74       | `.main_Set:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Set`. |
| 75       | `movzx eax, byte [rbx]`                | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 76       | `movzx ecx, byte [rbx+1]`              | It copies the number in memory at the address in `rbx` plus 1 (1 byte) into the larger register `ecx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 77       | `call Nand`                            | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 78       | `mov r15d, eax`                        | It copies the number in `eax` into `r15d`. `eax` keeps its number, the old number in `r15d` is gone. Writing to `r15d` sets the upper half of `r15` to 0. No flag changes. |
| 79       | `movzx eax, byte [rbx]`                | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 80       | `xor eax, 1`                           | It turns every bit of `eax` around where the number 1 has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 81       | `call Nand`                            | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 82       | `mov edx, eax`                         | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 83       | `.main_Loop:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Loop`. |
| 84       | `mov eax, r15d`                        | It copies the number in `r15d` into `eax`. `r15d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 85       | `mov ecx, r14d`                        | It copies the number in `r14d` into `ecx`. `r14d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 86       | `call Nand`                            | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 87       | `mov r13d, eax`                        | It copies the number in `eax` into `r13d`. `eax` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 88       | `mov ecx, edx`                         | It copies the number in `edx` into `ecx`. `edx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 89       | `call Nand`                            | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 90       | `mov r14d, eax`                        | It copies the number in `eax` into `r14d`. `eax` keeps its number, the old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 91       | `mov eax, r15d`                        | It copies the number in `r15d` into `eax`. `r15d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 92       | `mov ecx, r14d`                        | It copies the number in `r14d` into `ecx`. `r14d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 93       | `call Nand`                            | It calls the function `Nand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Nand`. When `Nand` is done, its `ret` comes back to the next line. What `Nand` does: Works like a NAND gate. |
| 94       | `mov r13d, eax`                        | It copies the number in `eax` into `r13d`. `eax` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 95       | `.main_Show:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 96       | `lea rcx, [Text]`                      | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 97       | `movzx r8d, byte [rbx+1]`              | It copies the number in memory at the address in `rbx` plus 1 (1 byte) into the larger register `r8d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 98       | `movzx edx, byte [rbx]`                | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 99       | `mov r9d, r13d`                        | It copies the number in `r13d` into `r9d`. `r13d` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 100      | `call printf`                          | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 101      | `add rbx, 2`                           | It adds the number 2 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 102      | `dec r12d`                             | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 103      | `jnz .main_Set`                        | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Set`. If no, it simply goes on with the next line. |
| 104      | `.main_Pop_Registers:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 105      | `xor eax, eax`                         | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 106      | `add rsp, 32`                          | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 107      | `pop r15`                              | It takes the top number from the stack and puts it into `r15`, then `rsp` becomes 8 larger. No flag changes. |
| 108      | `pop r14`                              | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 109      | `pop r13`                              | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 110      | `pop r12`                              | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 111      | `pop rbx`                              | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 112      | `ret`                                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `latch` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK008
PS> nasm -f win64 latch.asm
PS> gcc latch.obj -o latch.exe
PS> gdb -q .\latch.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff71bb71456 in main ()
(gdb) x/i $rip
=> 0x7ff71bb71456 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 8 latch
```

#### Step 1 of 186, line 64: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff71bb71456 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff71bb77170     140699298656624        r8  0x7471e0           7631328              * rip    0x7ff71bb71457     <main+1>
  rbx 0x7ff71bb77040     140699298656320        r9  0x7436f8           7616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff71bb77040    0x00007ff71bb710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff71bb714f0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff71bb77040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff71bb71456` and is now `0x7ff71bb71457`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb77040`.

#### Step 2 of 186, line 65: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff71bb71457 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff71bb77170     140699298656624        r8  0x7471e0           7631328              * rip    0x7ff71bb71459     <main+3>
  rbx 0x7ff71bb77040     140699298656320        r9  0x7436f8           7616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff71bb77040
0x5ffe88:    0x00007ff71bb710c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff71bb714f0    0x00000000005ffedc
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff71bb71457` and is now `0x7ff71bb71459`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 186, line 66: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff71bb71459 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff71bb77170     140699298656624        r8  0x7471e0           7631328              * rip    0x7ff71bb7145b     <main+5>
  rbx 0x7ff71bb77040     140699298656320        r9  0x7436f8           7616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x000000000073def0    0x0000000000000001
0x5ffe80:    0x00007ff71bb77040    0x00007ff71bb710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff71bb714f0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 7593712 (in hex `0x73def0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff71bb71459` and is now `0x7ff71bb7145b`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `f0 de 73 00 00 00 00 00`. As a number that is 7593712 (in hex `0x73def0`).

#### Step 4 of 186, line 67: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff71bb7145b <main+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x7ff71bb77170     140699298656624        r8  0x7471e0           7631328              * rip    0x7ff71bb7145d     <main+7>
  rbx 0x7ff71bb77040     140699298656320        r9  0x7436f8           7616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe68           0x5ffe68               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe68:    0x0000000000000000    0x000000000073def0
0x5ffe78:    0x0000000000000001    0x00007ff71bb77040
0x5ffe88:    0x00007ff71bb710c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe70` becomes `0x5ffe68`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe68`. `rip` was `0x7ff71bb7145b` and is now `0x7ff71bb7145d`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe68`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 5 of 186, line 68: `push r15`

*push r15 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff71bb7145d <main+7>:    push   r15
(gdb) stepi
(gdb) info registers
  rax 0x7ff71bb77170     140699298656624        r8  0x7471e0           7631328              * rip    0x7ff71bb7145f     <main+9>
  rbx 0x7ff71bb77040     140699298656320        r9  0x7436f8           7616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
0x5ffe80:    0x00007ff71bb77040    0x00007ff71bb710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe68` becomes `0x5ffe60`. Then the number 7593584 (in hex `0x73de70`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe68` and is now `0x5ffe60`. `rip` was `0x7ff71bb7145d` and is now `0x7ff71bb7145f`. The instruction is 2 bytes long (`41 57`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe60`, holds `70 de 73 00 00 00 00 00`. As a number that is 7593584 (in hex `0x73de70`).

#### Step 6 of 186, line 69: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff71bb7145f <main+9>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff71bb77170     140699298656624        r8  0x7471e0           7631328              * rip    0x7ff71bb71463     <main+13>
  rbx 0x7ff71bb77040     140699298656320        r9  0x7436f8           7616248              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 − 32 = 6291008 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe40`. `rip` was `0x7ff71bb7145f` and is now `0x7ff71bb71463`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 7 of 186, line 70: `lea rbx, [Inputs]`

*load address of the inputs*

```text
(gdb) x/i $rip
=> 0x7ff71bb71463 <main+13>:    lea    rbx,[rip+0x1b96]        # 0x7ff71bb73000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff71bb77170     140699298656624        r8  0x7471e0           7631328              * rip    0x7ff71bb7146a     <main+20>
* rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff71bb73000` goes into `rbx`. This is the address of `Inputs`.
- **Registers:**  `rbx` was `0x7ff71bb77040` and is now `0x7ff71bb73000`. `rip` was `0x7ff71bb71463` and is now `0x7ff71bb7146a`. The instruction is 7 bytes long (`48 8d 1d 96 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 186, line 71: `mov r12d, STEPS`

*load the number of steps*

```text
(gdb) x/i $rip
=> 0x7ff71bb7146a <main+20>:    mov    r12d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ff71bb77170     140699298656624        r8  0x7471e0           7631328              * rip    0x7ff71bb71470     <main+26>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x73def0           7593712                es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `4` into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x4`. `rip` was `0x7ff71bb7146a` and is now `0x7ff71bb71470`. The instruction is 6 bytes long (`41 bc 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 186, line 72: `xor r13d, r13d`

*the kept bit is 0*

```text
(gdb) x/i $rip
=> 0x7ff71bb71470 <main+26>:    xor    r13d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff71bb77170     140699298656624        r8  0x7471e0           7631328              * rip    0x7ff71bb71473     <main+29>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r13d`. Before, it held 7593712 (in hex `0x73def0`).
- **Registers:**  `r13` was `0x73def0` and is now `0x0`. `rip` was `0x7ff71bb71470` and is now `0x7ff71bb71473`. The instruction is 3 bytes long (`45 31 ed`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 186, line 73: `mov r14d, 1`

*its opposite is 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71473 <main+29>:    mov    r14d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ff71bb77170     140699298656624        r8  0x7471e0           7631328              * rip    0x7ff71bb71479     <main.main_Set>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s… * r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `r14d`. That fills 4 bytes. Before, `r14d` held `0`. That old number is gone now. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71473` and is now `0x7ff71bb71479`. The instruction is 6 bytes long (`41 be 01 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 186, line 75: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x7ff71bb71479 <main.main_Set>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb7147c     <main.main_Set+3>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73000`. That is the address: `0x7ff71bb73000`. That is the place that we call `Inputs`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rax` was `0x7ff71bb77170` and is now `0x1`. `rip` was `0x7ff71bb71479` and is now `0x7ff71bb7147c`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73000` (`Inputs`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 12 of 186, line 76: `movzx ecx, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x7ff71bb7147c <main.main_Set+3>:    movzx  ecx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff71bb73001
0x7ff71bb73001 <__data_start__+1>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb71480     <main.main_Set+7>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73001
0x7ff71bb73001 <__data_start__+1>:    0x01
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73000`. It calculates `rbx+0x1` and gets `0x7ff71bb73001`. That is the place that we call `Inputs+1`. It takes the small number `1` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rip` was `0x7ff71bb7147c` and is now `0x7ff71bb71480`. The instruction is 4 bytes long (`0f b6 4b 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73001` (`Inputs+1`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 13 of 186, line 77: `call Nand`

*0 only if a 1 must be written*

```text
(gdb) x/i $rip
=> 0x7ff71bb71480 <main.main_Set+7>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71485    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb71485`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb71480` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `85 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb71485`.

#### Step 14 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71485    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71485    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb71485     <main.main_Set+12>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x73de70           7593584                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb71485`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb71485`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `85 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 17 of 186, line 78: `mov r15d, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff71bb71485 <main.main_Set+12>:    mov    r15d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb71488     <main.main_Set+15>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40             * r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r15d`. The number is `0`. Before, `r15d` held `0x73de70`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r15d` is the lower half of `r15`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r15` was `0x73de70` and is now `0x0`. `rip` was `0x7ff71bb71485` and is now `0x7ff71bb71488`. The instruction is 3 bytes long (`41 89 c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 186, line 79: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x7ff71bb71488 <main.main_Set+15>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb7148b     <main.main_Set+18>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73000`. That is the address: `0x7ff71bb73000`. That is the place that we call `Inputs`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71488` and is now `0x7ff71bb7148b`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73000` (`Inputs`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 19 of 186, line 80: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb7148b <main.main_Set+18>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb7148e     <main.main_Set+21>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb7148b` and is now `0x7ff71bb7148e`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 186, line 81: `call Nand`

*0 only if a 0 must be written*

```text
(gdb) x/i $rip
=> 0x7ff71bb7148e <main.main_Set+21>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71493    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb71493`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb7148e` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `93 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb71493`.

#### Step 21 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71493    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71493    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb71493     <main.main_Set+26>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x73def0           7593712                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb71493`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb71493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `93 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 186, line 82: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff71bb71493 <main.main_Set+26>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb71495     <main.main_Loop>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held `0x73def0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x73def0` and is now `0x1`. `rip` was `0x7ff71bb71493` and is now `0x7ff71bb71495`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 186, line 84: `mov eax, r15d`

*load the signal for 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71495 <main.main_Loop>:    mov    eax,r15d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb71498     <main.main_Loop+3>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r15d` into `eax`. The number is `0`. Before, `eax` held `1`. That old number is gone now. `r15d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71495` and is now `0x7ff71bb71498`. The instruction is 3 bytes long (`44 89 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 186, line 85: `mov ecx, r14d`

*load the opposite bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb71498 <main.main_Loop+3>:    mov    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb7149b     <main.main_Loop+6>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r14d` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r14d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb71498` and is now `0x7ff71bb7149b`. The instruction is 3 bytes long (`44 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 186, line 86: `call Nand`

*first gate of the loop*

```text
(gdb) x/i $rip
=> 0x7ff71bb7149b <main.main_Loop+6>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714a0    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb714a0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb7149b` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `a0 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb714a0`.

#### Step 28 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714a0    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714a0    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb714a0     <main.main_Loop+11>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb714a0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb714a0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `a0 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 186, line 87: `mov r13d, eax`

*it is the kept bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb714a0 <main.main_Loop+11>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb714a3     <main.main_Loop+14>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. Before, `r13d` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb714a0` and is now `0x7ff71bb714a3`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 186, line 88: `mov ecx, edx`

*load the signal for 0*

```text
(gdb) x/i $rip
=> 0x7ff71bb714a3 <main.main_Loop+14>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb714a5     <main.main_Loop+16>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb714a3` and is now `0x7ff71bb714a5`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 186, line 89: `call Nand`

*second gate of the loop*

```text
(gdb) x/i $rip
=> 0x7ff71bb714a5 <main.main_Loop+16>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714aa    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb714aa`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb714a5` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `aa 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb714aa`.

#### Step 34 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714aa    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714aa    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb714aa     <main.main_Loop+21>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb714aa`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb714aa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `aa 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 37 of 186, line 90: `mov r14d, eax`

*it is the opposite bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb714aa <main.main_Loop+21>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb714ad     <main.main_Loop+24>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s… * r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `0`. Before, `r14d` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb714aa` and is now `0x7ff71bb714ad`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 186, line 91: `mov eax, r15d`

*load the signal for 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb714ad <main.main_Loop+24>:    mov    eax,r15d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb714b0     <main.main_Loop+27>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r15d` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r15d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb714ad` and is now `0x7ff71bb714b0`. The instruction is 3 bytes long (`44 89 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 186, line 92: `mov ecx, r14d`

*load the new opposite bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb714b0 <main.main_Loop+27>:    mov    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb714b3     <main.main_Loop+30>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r14d` into `ecx`. The number is `0`. Before, `ecx` held `1`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb714b0` and is now `0x7ff71bb714b3`. The instruction is 3 bytes long (`44 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 186, line 93: `call Nand`

*the first gate sees the change*

```text
(gdb) x/i $rip
=> 0x7ff71bb714b3 <main.main_Loop+30>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714b8    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb714b8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb714b3` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `b8 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb714b8`.

#### Step 41 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7471e0           7631328              * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714b8    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714b8    0x000000000000003e
0x5ffe48:    0x00007ffd15f29327    0x00007ff71bb77040
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb714b8     <main.main_Loop+35>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb714b8`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb714b8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `b8 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 186, line 94: `mov r13d, eax`

*now the bit is calm*

```text
(gdb) x/i $rip
=> 0x7ff71bb714b8 <main.main_Loop+35>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb714bb     <main.main_Show>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb714b8` and is now `0x7ff71bb714bb`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 186, line 96: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71bb714bb <main.main_Show>:    lea    rcx,[rip+0x1b46]        # 0x7ff71bb73008 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7471e0           7631328              * rip    0x7ff71bb714c2     <main.main_Show+7>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
* rcx 0x7ff71bb73008     140699298639880        r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff71bb73008` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff71bb73008`. `rip` was `0x7ff71bb714bb` and is now `0x7ff71bb714c2`. The instruction is 7 bytes long (`48 8d 0d 46 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 186, line 97: `movzx r8d, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x7ff71bb714c2 <main.main_Show+7>:    movzx  r8d,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff71bb73001
0x7ff71bb73001 <__data_start__+1>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x1                1                    * rip    0x7ff71bb714c7     <main.main_Show+12>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x7ff71bb73008     140699298639880        r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73001
0x7ff71bb73001 <__data_start__+1>:    0x01
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73000`. It calculates `rbx+0x1` and gets `0x7ff71bb73001`. That is the place that we call `Inputs+1`. It takes the small number `1` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `r8` was `0x7471e0` and is now `0x1`. `rip` was `0x7ff71bb714c2` and is now `0x7ff71bb714c7`. The instruction is 5 bytes long (`44 0f b6 43 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73001` (`Inputs+1`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 47 of 186, line 98: `movzx edx, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x7ff71bb714c7 <main.main_Show+12>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x1                1                    * rip    0x7ff71bb714ca     <main.main_Show+15>
  rbx 0x7ff71bb73000     140699298639872        r9  0x7436f8           7616248                eflags 0x202              [ IF ]
  rcx 0x7ff71bb73008     140699298639880        r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73000`. That is the address: `0x7ff71bb73000`. That is the place that we call `Inputs`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rip` was `0x7ff71bb714c7` and is now `0x7ff71bb714ca`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73000` (`Inputs`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 48 of 186, line 99: `mov r9d, r13d`

*load the kept bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb714ca <main.main_Show+15>:    mov    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x1                1                    * rip    0x7ff71bb714cd     <main.main_Show+18>
  rbx 0x7ff71bb73000     140699298639872      * r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff71bb73008     140699298639880        r10 0x1aa6075aa049     29300390273097         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff71bb77040    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r9d`. The number is `1`. Before, `r9d` held `0x7436f8`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x7436f8` and is now `0x1`. `rip` was `0x7ff71bb714ca` and is now `0x7ff71bb714cd`. The instruction is 3 bytes long (`45 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 186, line 100: `call printf`

*show them*

```text
(gdb) x/i $rip
=> 0x7ff71bb714cd <main.main_Show+18>:    call   0x7ff71bb72640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714d2     <main.main_Show+23>
  rbx 0x7ff71bb73000     140699298639872      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffd90           6290832              * r10 0x5ffa5f           6290015                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x18`. `rcx` was `0x7ff71bb73008` and is now `0x5ffd90`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0x1` and is now `0x2042`. `r10` was `0x1aa6075aa049` and is now `0x5ffa5f`. `r11` was `0x5ffe88` and is now `0x5ffc90`. `rip` was `0x7ff71bb714cd` and is now `0x7ff71bb714d2`. The instruction is 5 bytes long (`e8 6e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 186, line 101: `add rbx, 2`

*go to the next step*

```text
(gdb) x/i $rip
=> 0x7ff71bb714d2 <main.main_Show+23>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714d6     <main.main_Show+27>
* rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x7ff71bb73000`. The processor calculates 0x7ff71bb73000 + 2 = 0x7ff71bb73002 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff71bb73000` and is now `0x7ff71bb73002`. `rip` was `0x7ff71bb714d2` and is now `0x7ff71bb714d6`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 186, line 102: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff71bb714d6 <main.main_Show+27>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714d9     <main.main_Show+30>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                    * r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x7ff71bb714d6` and is now `0x7ff71bb714d9`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 186, line 103: `jnz .main_Set`

*repeat for all steps*

```text
(gdb) x/i $rip
=> 0x7ff71bb714d9 <main.main_Show+30>:    jne    0x7ff71bb71479 <main.main_Set>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71479     <main.main_Set>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Set`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff71bb714d9` and is now `0x7ff71bb71479`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 186, line 75: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x7ff71bb71479 <main.main_Set>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff71bb73002
0x7ff71bb73002 <__data_start__+2>:    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb7147c     <main.main_Set+3>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73002
0x7ff71bb73002 <__data_start__+2>:    0x00
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73002`. That is the address: `0x7ff71bb73002`. That is the place that we call `Inputs+2`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rax` was `0x18` and is now `0x0`. `rip` was `0x7ff71bb71479` and is now `0x7ff71bb7147c`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73002` (`Inputs+2`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 54 of 186, line 76: `movzx ecx, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x7ff71bb7147c <main.main_Set+3>:    movzx  ecx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff71bb73003
0x7ff71bb73003 <__data_start__+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71480     <main.main_Set+7>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73003
0x7ff71bb73003 <__data_start__+3>:    0x00
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73002`. It calculates `rbx+0x1` and gets `0x7ff71bb73003`. That is the place that we call `Inputs+3`. It takes the small number `0` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rcx` was `0x5ffd90` and is now `0x0`. `rip` was `0x7ff71bb7147c` and is now `0x7ff71bb71480`. The instruction is 4 bytes long (`0f b6 4b 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73003` (`Inputs+3`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 55 of 186, line 77: `call Nand`

*0 only if a 1 must be written*

```text
(gdb) x/i $rip
=> 0x7ff71bb71480 <main.main_Set+7>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71485    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb71485`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb71480` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `85 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb71485`.

#### Step 56 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71485    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71485    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71485     <main.main_Set+12>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x0                0                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb71485`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb71485`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `85 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 59 of 186, line 78: `mov r15d, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff71bb71485 <main.main_Set+12>:    mov    r15d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71488     <main.main_Set+15>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40             * r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r15d`. The number is `1`. Before, `r15d` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r15d` is the lower half of `r15`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r15` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71485` and is now `0x7ff71bb71488`. The instruction is 3 bytes long (`41 89 c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 186, line 79: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x7ff71bb71488 <main.main_Set+15>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff71bb73002
0x7ff71bb73002 <__data_start__+2>:    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb7148b     <main.main_Set+18>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73002
0x7ff71bb73002 <__data_start__+2>:    0x00
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73002`. That is the address: `0x7ff71bb73002`. That is the place that we call `Inputs+2`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71488` and is now `0x7ff71bb7148b`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73002` (`Inputs+2`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 61 of 186, line 80: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb7148b <main.main_Set+18>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb7148e     <main.main_Set+21>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb7148b` and is now `0x7ff71bb7148e`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 186, line 81: `call Nand`

*0 only if a 0 must be written*

```text
(gdb) x/i $rip
=> 0x7ff71bb7148e <main.main_Set+21>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71493    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb71493`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb7148e` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `93 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb71493`.

#### Step 63 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71493    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71493    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71493     <main.main_Set+26>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb71493`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb71493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `93 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 66 of 186, line 82: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff71bb71493 <main.main_Set+26>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71495     <main.main_Loop>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff71bb71493` and is now `0x7ff71bb71495`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 186, line 84: `mov eax, r15d`

*load the signal for 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71495 <main.main_Loop>:    mov    eax,r15d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71498     <main.main_Loop+3>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r15d` into `eax`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r15d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb71495` and is now `0x7ff71bb71498`. The instruction is 3 bytes long (`44 89 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 186, line 85: `mov ecx, r14d`

*load the opposite bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb71498 <main.main_Loop+3>:    mov    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb7149b     <main.main_Loop+6>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r14d` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r14d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb71498` and is now `0x7ff71bb7149b`. The instruction is 3 bytes long (`44 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 186, line 86: `call Nand`

*first gate of the loop*

```text
(gdb) x/i $rip
=> 0x7ff71bb7149b <main.main_Loop+6>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714a0    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb714a0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb7149b` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `a0 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb714a0`.

#### Step 70 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714a0    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714a0    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714a0     <main.main_Loop+11>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb714a0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb714a0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `a0 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 73 of 186, line 87: `mov r13d, eax`

*it is the kept bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb714a0 <main.main_Loop+11>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714a3     <main.main_Loop+14>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb714a0` and is now `0x7ff71bb714a3`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 186, line 88: `mov ecx, edx`

*load the signal for 0*

```text
(gdb) x/i $rip
=> 0x7ff71bb714a3 <main.main_Loop+14>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714a5     <main.main_Loop+16>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb714a3` and is now `0x7ff71bb714a5`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 186, line 89: `call Nand`

*second gate of the loop*

```text
(gdb) x/i $rip
=> 0x7ff71bb714a5 <main.main_Loop+16>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714aa    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb714aa`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb714a5` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `aa 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb714aa`.

#### Step 76 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714aa    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714aa    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714aa     <main.main_Loop+21>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb714aa`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb714aa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `aa 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 79 of 186, line 90: `mov r14d, eax`

*it is the opposite bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb714aa <main.main_Loop+21>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714ad     <main.main_Loop+24>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb714aa` and is now `0x7ff71bb714ad`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 186, line 91: `mov eax, r15d`

*load the signal for 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb714ad <main.main_Loop+24>:    mov    eax,r15d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714b0     <main.main_Loop+27>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r15d` into `eax`. The number is `1`. Before, `eax` held `0`. That old number is gone now. `r15d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb714ad` and is now `0x7ff71bb714b0`. The instruction is 3 bytes long (`44 89 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 186, line 92: `mov ecx, r14d`

*load the new opposite bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb714b0 <main.main_Loop+27>:    mov    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714b3     <main.main_Loop+30>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r14d` into `ecx`. The number is `0`. Before, `ecx` held `1`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb714b0` and is now `0x7ff71bb714b3`. The instruction is 3 bytes long (`44 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 186, line 93: `call Nand`

*the first gate sees the change*

```text
(gdb) x/i $rip
=> 0x7ff71bb714b3 <main.main_Loop+30>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714b8    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb714b8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb714b3` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `b8 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb714b8`.

#### Step 83 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714b8    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714b8    0x000000000000003e
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714b8     <main.main_Loop+35>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb714b8`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb714b8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `b8 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 86 of 186, line 94: `mov r13d, eax`

*now the bit is calm*

```text
(gdb) x/i $rip
=> 0x7ff71bb714b8 <main.main_Loop+35>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714bb     <main.main_Show>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb714b8` and is now `0x7ff71bb714bb`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 186, line 96: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71bb714bb <main.main_Show>:    lea    rcx,[rip+0x1b46]        # 0x7ff71bb73008 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714c2     <main.main_Show+7>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff71bb73008     140699298639880        r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff71bb73008` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff71bb73008`. `rip` was `0x7ff71bb714bb` and is now `0x7ff71bb714c2`. The instruction is 7 bytes long (`48 8d 0d 46 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 186, line 97: `movzx r8d, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x7ff71bb714c2 <main.main_Show+7>:    movzx  r8d,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff71bb73003
0x7ff71bb73003 <__data_start__+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff71bb714c7     <main.main_Show+12>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff71bb73008     140699298639880        r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73003
0x7ff71bb73003 <__data_start__+3>:    0x00
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73002`. It calculates `rbx+0x1` and gets `0x7ff71bb73003`. That is the place that we call `Inputs+3`. It takes the small number `0` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff71bb714c2` and is now `0x7ff71bb714c7`. The instruction is 5 bytes long (`44 0f b6 43 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73003` (`Inputs+3`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 89 of 186, line 98: `movzx edx, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x7ff71bb714c7 <main.main_Show+12>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff71bb73002
0x7ff71bb73002 <__data_start__+2>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff71bb714ca     <main.main_Show+15>
  rbx 0x7ff71bb73002     140699298639874        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff71bb73008     140699298639880        r10 0x5ffa5f           6290015                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73002
0x7ff71bb73002 <__data_start__+2>:    0x00
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73002`. That is the address: `0x7ff71bb73002`. That is the place that we call `Inputs+2`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb714c7` and is now `0x7ff71bb714ca`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73002` (`Inputs+2`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 90 of 186, line 99: `mov r9d, r13d`

*load the kept bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb714ca <main.main_Show+15>:    mov    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff71bb714cd     <main.main_Show+18>
  rbx 0x7ff71bb73002     140699298639874      * r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff71bb73008     140699298639880        r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r9d`. The number is `1`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x1`. `rip` was `0x7ff71bb714ca` and is now `0x7ff71bb714cd`. The instruction is 3 bytes long (`45 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 186, line 100: `call printf`

*show them*

```text
(gdb) x/i $rip
=> 0x7ff71bb714cd <main.main_Show+18>:    call   0x7ff71bb72640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714d2     <main.main_Show+23>
  rbx 0x7ff71bb73002     140699298639874      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x18`. `rcx` was `0x7ff71bb73008` and is now `0x5ffd90`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x1` and is now `0x2042`. `rip` was `0x7ff71bb714cd` and is now `0x7ff71bb714d2`. The instruction is 5 bytes long (`e8 6e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 92 of 186, line 101: `add rbx, 2`

*go to the next step*

```text
(gdb) x/i $rip
=> 0x7ff71bb714d2 <main.main_Show+23>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714d6     <main.main_Show+27>
* rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x7ff71bb73002`. The processor calculates 0x7ff71bb73002 + 2 = 0x7ff71bb73004 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff71bb73002` and is now `0x7ff71bb73004`. `rip` was `0x7ff71bb714d2` and is now `0x7ff71bb714d6`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 186, line 102: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff71bb714d6 <main.main_Show+27>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714d9     <main.main_Show+30>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x7ff71bb714d6` and is now `0x7ff71bb714d9`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 186, line 103: `jnz .main_Set`

*repeat for all steps*

```text
(gdb) x/i $rip
=> 0x7ff71bb714d9 <main.main_Show+30>:    jne    0x7ff71bb71479 <main.main_Set>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71479     <main.main_Set>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Set`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff71bb714d9` and is now `0x7ff71bb71479`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 186, line 75: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x7ff71bb71479 <main.main_Set>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff71bb73004
0x7ff71bb73004 <__data_start__+4>:    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb7147c     <main.main_Set+3>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73004
0x7ff71bb73004 <__data_start__+4>:    0x00
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73004`. That is the address: `0x7ff71bb73004`. That is the place that we call `Inputs+4`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rax` was `0x18` and is now `0x0`. `rip` was `0x7ff71bb71479` and is now `0x7ff71bb7147c`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73004` (`Inputs+4`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 96 of 186, line 76: `movzx ecx, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x7ff71bb7147c <main.main_Set+3>:    movzx  ecx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff71bb73005
0x7ff71bb73005 <__data_start__+5>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71480     <main.main_Set+7>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73005
0x7ff71bb73005 <__data_start__+5>:    0x01
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73004`. It calculates `rbx+0x1` and gets `0x7ff71bb73005`. That is the place that we call `Inputs+5`. It takes the small number `1` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rcx` was `0x5ffd90` and is now `0x1`. `rip` was `0x7ff71bb7147c` and is now `0x7ff71bb71480`. The instruction is 4 bytes long (`0f b6 4b 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73005` (`Inputs+5`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 97 of 186, line 77: `call Nand`

*0 only if a 1 must be written*

```text
(gdb) x/i $rip
=> 0x7ff71bb71480 <main.main_Set+7>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71485    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb71485`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb71480` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `85 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb71485`.

#### Step 98 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71485    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71485    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71485     <main.main_Set+12>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb71485`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb71485`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `85 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 101 of 186, line 78: `mov r15d, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff71bb71485 <main.main_Set+12>:    mov    r15d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71488     <main.main_Set+15>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r15d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r15d` is the lower half of `r15`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb71485` and is now `0x7ff71bb71488`. The instruction is 3 bytes long (`41 89 c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 186, line 79: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x7ff71bb71488 <main.main_Set+15>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff71bb73004
0x7ff71bb73004 <__data_start__+4>:    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb7148b     <main.main_Set+18>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73004
0x7ff71bb73004 <__data_start__+4>:    0x00
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73004`. That is the address: `0x7ff71bb73004`. That is the place that we call `Inputs+4`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71488` and is now `0x7ff71bb7148b`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73004` (`Inputs+4`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 103 of 186, line 80: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb7148b <main.main_Set+18>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb7148e     <main.main_Set+21>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb7148b` and is now `0x7ff71bb7148e`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 186, line 81: `call Nand`

*0 only if a 0 must be written*

```text
(gdb) x/i $rip
=> 0x7ff71bb7148e <main.main_Set+21>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71493    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb71493`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb7148e` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `93 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb71493`.

#### Step 105 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71493    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71493    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71493     <main.main_Set+26>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb71493`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb71493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `93 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 108 of 186, line 82: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff71bb71493 <main.main_Set+26>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71495     <main.main_Loop>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff71bb71493` and is now `0x7ff71bb71495`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 186, line 84: `mov eax, r15d`

*load the signal for 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71495 <main.main_Loop>:    mov    eax,r15d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71498     <main.main_Loop+3>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r15d` into `eax`. The number is `1`. Before, `eax` held `0`. That old number is gone now. `r15d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71495` and is now `0x7ff71bb71498`. The instruction is 3 bytes long (`44 89 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 186, line 85: `mov ecx, r14d`

*load the opposite bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb71498 <main.main_Loop+3>:    mov    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb7149b     <main.main_Loop+6>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r14d` into `ecx`. The number is `0`. Before, `ecx` held `1`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71498` and is now `0x7ff71bb7149b`. The instruction is 3 bytes long (`44 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 186, line 86: `call Nand`

*first gate of the loop*

```text
(gdb) x/i $rip
=> 0x7ff71bb7149b <main.main_Loop+6>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714a0    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb714a0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb7149b` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `a0 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb714a0`.

#### Step 112 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714a0    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714a0    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714a0     <main.main_Loop+11>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb714a0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb714a0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `a0 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 115 of 186, line 87: `mov r13d, eax`

*it is the kept bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb714a0 <main.main_Loop+11>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714a3     <main.main_Loop+14>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb714a0` and is now `0x7ff71bb714a3`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 186, line 88: `mov ecx, edx`

*load the signal for 0*

```text
(gdb) x/i $rip
=> 0x7ff71bb714a3 <main.main_Loop+14>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714a5     <main.main_Loop+16>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb714a3` and is now `0x7ff71bb714a5`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 186, line 89: `call Nand`

*second gate of the loop*

```text
(gdb) x/i $rip
=> 0x7ff71bb714a5 <main.main_Loop+16>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714aa    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb714aa`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb714a5` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `aa 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb714aa`.

#### Step 118 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714aa    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714aa    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714aa     <main.main_Loop+21>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb714aa`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb714aa`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `aa 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 121 of 186, line 90: `mov r14d, eax`

*it is the opposite bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb714aa <main.main_Loop+21>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714ad     <main.main_Loop+24>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s… * r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `1`. Before, `r14d` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb714aa` and is now `0x7ff71bb714ad`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 186, line 91: `mov eax, r15d`

*load the signal for 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb714ad <main.main_Loop+24>:    mov    eax,r15d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714b0     <main.main_Loop+27>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r15d` into `eax`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r15d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb714ad` and is now `0x7ff71bb714b0`. The instruction is 3 bytes long (`44 89 f8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 186, line 92: `mov ecx, r14d`

*load the new opposite bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb714b0 <main.main_Loop+27>:    mov    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714b3     <main.main_Loop+30>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r14d` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `r14d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb714b0` and is now `0x7ff71bb714b3`. The instruction is 3 bytes long (`44 89 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 186, line 93: `call Nand`

*the first gate sees the change*

```text
(gdb) x/i $rip
=> 0x7ff71bb714b3 <main.main_Loop+30>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714b8    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb714b8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb714b3` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `b8 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb714b8`.

#### Step 125 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714b8    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb714b8    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000000
0x5ffe58:    0x0000000000000001    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714b8     <main.main_Loop+35>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb714b8`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb714b8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `b8 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 128 of 186, line 94: `mov r13d, eax`

*now the bit is calm*

```text
(gdb) x/i $rip
=> 0x7ff71bb714b8 <main.main_Loop+35>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714bb     <main.main_Show>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is `0`. Before, `r13d` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb714b8` and is now `0x7ff71bb714bb`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 186, line 96: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff71bb714bb <main.main_Show>:    lea    rcx,[rip+0x1b46]        # 0x7ff71bb73008 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714c2     <main.main_Show+7>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff71bb73008     140699298639880        r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff71bb73008` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff71bb73008`. `rip` was `0x7ff71bb714bb` and is now `0x7ff71bb714c2`. The instruction is 7 bytes long (`48 8d 0d 46 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 186, line 97: `movzx r8d, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x7ff71bb714c2 <main.main_Show+7>:    movzx  r8d,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff71bb73005
0x7ff71bb73005 <__data_start__+5>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x1                1                    * rip    0x7ff71bb714c7     <main.main_Show+12>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff71bb73008     140699298639880        r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73005
0x7ff71bb73005 <__data_start__+5>:    0x01
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73004`. It calculates `rbx+0x1` and gets `0x7ff71bb73005`. That is the place that we call `Inputs+5`. It takes the small number `1` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1`. `rip` was `0x7ff71bb714c2` and is now `0x7ff71bb714c7`. The instruction is 5 bytes long (`44 0f b6 43 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73005` (`Inputs+5`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 131 of 186, line 98: `movzx edx, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x7ff71bb714c7 <main.main_Show+12>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff71bb73004
0x7ff71bb73004 <__data_start__+4>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1                1                    * rip    0x7ff71bb714ca     <main.main_Show+15>
  rbx 0x7ff71bb73004     140699298639876        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff71bb73008     140699298639880        r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73004
0x7ff71bb73004 <__data_start__+4>:    0x00
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73004`. That is the address: `0x7ff71bb73004`. That is the place that we call `Inputs+4`. It takes the small number `0` from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x7ff71bb714c7` and is now `0x7ff71bb714ca`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73004` (`Inputs+4`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 132 of 186, line 99: `mov r9d, r13d`

*load the kept bit*

```text
(gdb) x/i $rip
=> 0x7ff71bb714ca <main.main_Show+15>:    mov    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x1                1                    * rip    0x7ff71bb714cd     <main.main_Show+18>
  rbx 0x7ff71bb73004     140699298639876      * r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff71bb73008     140699298639880        r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000000    0x0000000000000001
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r9d`. The number is `0`. Before, `r9d` held 8258 (in hex `0x2042`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x2042` and is now `0x0`. `rip` was `0x7ff71bb714ca` and is now `0x7ff71bb714cd`. The instruction is 3 bytes long (`45 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 186, line 100: `call printf`

*show them*

```text
(gdb) x/i $rip
=> 0x7ff71bb714cd <main.main_Show+18>:    call   0x7ff71bb72640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714d2     <main.main_Show+23>
  rbx 0x7ff71bb73004     140699298639876      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x0000000000000000
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rcx` was `0x7ff71bb73008` and is now `0x5ffd90`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `rip` was `0x7ff71bb714cd` and is now `0x7ff71bb714d2`. The instruction is 5 bytes long (`e8 6e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 134 of 186, line 101: `add rbx, 2`

*go to the next step*

```text
(gdb) x/i $rip
=> 0x7ff71bb714d2 <main.main_Show+23>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714d6     <main.main_Show+27>
* rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x0000000000000000
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x7ff71bb73004`. The processor calculates 0x7ff71bb73004 + 2 = 0x7ff71bb73006 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff71bb73004` and is now `0x7ff71bb73006`. `rip` was `0x7ff71bb714d2` and is now `0x7ff71bb714d6`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 186, line 102: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x7ff71bb714d6 <main.main_Show+27>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb714d9     <main.main_Show+30>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x0000000000000000
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x7ff71bb714d6` and is now `0x7ff71bb714d9`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 186, line 103: `jnz .main_Set`

*repeat for all steps*

```text
(gdb) x/i $rip
=> 0x7ff71bb714d9 <main.main_Show+30>:    jne    0x7ff71bb71479 <main.main_Set>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71479     <main.main_Set>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x0000000000000000
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Set`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff71bb714d9` and is now `0x7ff71bb71479`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 186, line 75: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x7ff71bb71479 <main.main_Set>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff71bb73006
0x7ff71bb73006 <__data_start__+6>:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb7147c     <main.main_Set+3>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x0000000000000000
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73006
0x7ff71bb73006 <__data_start__+6>:    0x01
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73006`. That is the address: `0x7ff71bb73006`. That is the place that we call `Inputs+6`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rax` was `0x18` and is now `0x1`. `rip` was `0x7ff71bb71479` and is now `0x7ff71bb7147c`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73006` (`Inputs+6`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 138 of 186, line 76: `movzx ecx, byte [rbx+1]`

*load write*

```text
(gdb) x/i $rip
=> 0x7ff71bb7147c <main.main_Set+3>:    movzx  ecx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff71bb73007
0x7ff71bb73007 <__data_start__+7>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71480     <main.main_Set+7>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x0000000000000000
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73007
0x7ff71bb73007 <__data_start__+7>:    0x00
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73006`. It calculates `rbx+0x1` and gets `0x7ff71bb73007`. That is the place that we call `Inputs+7`. It takes the small number `0` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rcx` was `0x5ffd90` and is now `0x0`. `rip` was `0x7ff71bb7147c` and is now `0x7ff71bb71480`. The instruction is 4 bytes long (`0f b6 4b 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73007` (`Inputs+7`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 139 of 186, line 77: `call Nand`

*0 only if a 1 must be written*

```text
(gdb) x/i $rip
=> 0x7ff71bb71480 <main.main_Set+7>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71485    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000001
0x5ffe58:    0x0000000000000000    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb71485`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb71480` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `85 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb71485`.

#### Step 140 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71485    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000001
0x5ffe58:    0x0000000000000000    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71485    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000001
0x5ffe58:    0x0000000000000000    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71485     <main.main_Set+12>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x0000000000000000
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb71485`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb71485`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `85 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 143 of 186, line 78: `mov r15d, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff71bb71485 <main.main_Set+12>:    mov    r15d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71488     <main.main_Set+15>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x0000000000000000
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r15d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r15d` is the lower half of `r15`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff71bb71485` and is now `0x7ff71bb71488`. The instruction is 3 bytes long (`41 89 c7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 186, line 79: `movzx eax, byte [rbx]`

*load data*

```text
(gdb) x/i $rip
=> 0x7ff71bb71488 <main.main_Set+15>:    movzx  eax,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff71bb73006
0x7ff71bb73006 <__data_start__+6>:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb7148b     <main.main_Set+18>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x0000000000000000
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/1xb 0x7ff71bb73006
0x7ff71bb73006 <__data_start__+6>:    0x01
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff71bb73006`. That is the address: `0x7ff71bb73006`. That is the place that we call `Inputs+6`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rip` was `0x7ff71bb71488` and is now `0x7ff71bb7148b`. The instruction is 3 bytes long (`0f b6 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff71bb73006` (`Inputs+6`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 145 of 186, line 80: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb7148b <main.main_Set+18>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb7148e     <main.main_Set+21>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x0000000000000000
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff71bb7148b` and is now `0x7ff71bb7148e`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 186, line 81: `call Nand`

*0 only if a 0 must be written*

```text
(gdb) x/i $rip
=> 0x7ff71bb7148e <main.main_Set+21>:    call   0x7ff71bb71450 <Nand.Nand_Start>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71450     <Nand.Nand_Start>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71493    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000001
0x5ffe58:    0x0000000000000000    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff71bb71493`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Nand`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff71bb7148e` and is now `0x7ff71bb71450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `93 14 b7 1b f7 7f 00 00`. As a number that is `0x7ff71bb71493`.

#### Step 147 of 186, line 50: `and eax, ecx`

*1 only if both are 1*

```text
(gdb) x/i $rip
=> 0x7ff71bb71450 <Nand.Nand_Start>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71452     <Nand.Nand_Start+2>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71493    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000001
0x5ffe58:    0x0000000000000000    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff71bb71450` and is now `0x7ff71bb71452`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 186, line 51: `xor eax, 1`

*turn it around*

```text
(gdb) x/i $rip
=> 0x7ff71bb71452 <Nand.Nand_Start+2>:    xor    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71455     <Nand.Nand_Start+5>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff71bb71493    0x000000000000003e
0x5ffe48:    0x0000000000000000    0x0000000000000001
0x5ffe58:    0x0000000000000000    0x000000000073de70
0x5ffe68:    0x0000000000000000    0x000000000073def0
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff71bb71452` and is now `0x7ff71bb71455`. The instruction is 3 bytes long (`83 f0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 186, line 52: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff71bb71455 <Nand.Nand_Start+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71493     <main.main_Set+26>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x0000000000000000
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff71bb71493`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff71bb71455` and is now `0x7ff71bb71493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `93 14 b7 1b f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 150 of 186, line 82: `mov edx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff71bb71493 <main.main_Set+26>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff71bb71495     <main.main_Loop>
  rbx 0x7ff71bb73006     140699298639878        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x5ffa5f           6290015                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff71bb77048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x0000000000000000
0x5ffe50:    0x0000000000000001    0x0000000000000000
0x5ffe60:    0x000000000073de70    0x0000000000000000
0x5ffe70:    0x000000000073def0    0x0000000000000001
(gdb) x/36xb 0x7ff71bb73000
0x7ff71bb73000 <__data_start__>:    0x01    0x01    0x00    0x00    0x00    0x01    0x01    0x00
0x7ff71bb73008 <Text>:    0x64    0x61    0x74    0x61    0x20    0x25    0x64    0x20
0x7ff71bb73010 <Text+8>:    0x20    0x77    0x72    0x69    0x74    0x65    0x20    0x25
0x7ff71bb73018 <Text+16>:    0x64    0x20    0x20    0x6b    0x65    0x70    0x74    0x20
0x7ff71bb73020 <Text+24>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff71bb71493` and is now `0x7ff71bb71495`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 150 of the 186 steps of `latch`.** You find all of them in the extra book [07-remember.pdf](../textbook/steps/07-remember.pdf).

---

[Back to Week 8](WEEK008.md)
