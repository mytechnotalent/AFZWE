# Week 7a: Every Line and Every Step in GDB

This is the second notebook of [Week 7](WEEK007.md), *The Adder: How Gates Calculate and What a Carry Is*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `adder.asm`: the source code

```nasm
;
; FILE: adder.asm
;
; DESCRIPTION:
; Adds two numbers bit by bit, like the wires in the processor.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

FIRST                         equ 42                            ; first number
SECOND                        equ 23                            ; second number
BEHIND_BYTE                   equ 256                           ; place behind the last bit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d + %d = %d", 10, 0                               ; line for the numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds two bytes with AND, OR and XOR.
;
; @details r13d collects the sum, r14d is the carry, r15d is the value of the place.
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
  mov       ebx, FIRST                                          ; load the first number
  mov       r12d, SECOND                                        ; load the second number
  xor       r13d, r13d                                          ; the sum is 0
  xor       r14d, r14d                                          ; no carry yet
  mov       r15d, 1                                             ; begin at the last place
.main_Half:
  mov       eax, ebx                                            ; copy the first number
  and       eax, 1                                              ; keep its last bit
  mov       ecx, r12d                                           ; copy the second number
  and       ecx, 1                                              ; keep its last bit
  mov       edx, eax                                            ; copy the first bit
  xor       edx, ecx                                            ; first XOR gate
  and       eax, ecx                                            ; first AND gate
.main_Full:
  mov       ecx, edx                                            ; copy the result of the XOR gate
  xor       edx, r14d                                           ; second XOR gate, the sum bit
  and       ecx, r14d                                           ; second AND gate
  or        eax, ecx                                            ; the OR gate makes the new carry
  mov       r14d, eax                                           ; keep it for the next place
  imul      edx, r15d                                           ; give the bit its value
  or        r13d, edx                                           ; put it into the sum
.main_Next:
  shr       ebx, 1                                              ; next bit of the first number
  shr       r12d, 1                                             ; next bit of the second number
  shl       r15d, 1                                             ; the next place is worth double
  cmp       r15d, BEHIND_BYTE                                   ; compare with the end
  jne       .main_Half                                          ; repeat for all eight bits
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, FIRST                                          ; load the first number
  mov       r8d, SECOND                                         ; load the second number
  mov       r9d, r13d                                           ; load the sum
  call      printf                                              ; show them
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

| **Line** | **Code**                   | **What it does**                                             |
| -------- | -------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`              | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`            | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`              | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `FIRST equ 42`             | It gives a number a name: `FIRST` means `42` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `SECOND equ 23`            | It gives a number a name: `SECOND` means `23` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `BEHIND_BYTE equ 256`      | It gives a number a name: `BEHIND_BYTE` means `256` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`            | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Text:`                    | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "%d + %d = %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`            | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                    | The function `main` begins here. What it does: Adds two bytes with AND, OR and XOR. |
| 45       | `.main_Push_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `push rbx`                 | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `push r12`                 | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `push r13`                 | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 49       | `push r14`                 | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 50       | `push r15`                 | It puts the number in `r15` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `sub rsp, 32`              | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 52       | `mov ebx, FIRST`           | It puts the number `FIRST` (that is 42) into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 53       | `mov r12d, SECOND`         | It puts the number `SECOND` (that is 23) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 54       | `xor r13d, r13d`           | It compares `r13d` with itself, bit by bit. Equal bits give 0, so `r13d` becomes 0. This is the short way to write 0 into a register. Writing to `r13d` sets the upper half of `r13` to 0. ZF becomes 1. |
| 55       | `xor r14d, r14d`           | It compares `r14d` with itself, bit by bit. Equal bits give 0, so `r14d` becomes 0. This is the short way to write 0 into a register. Writing to `r14d` sets the upper half of `r14` to 0. ZF becomes 1. |
| 56       | `mov r15d, 1`              | It puts the number 1 into `r15d`. The old number in `r15d` is gone. Writing to `r15d` sets the upper half of `r15` to 0. No flag changes. |
| 57       | `.main_Half:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Half`. |
| 58       | `mov eax, ebx`             | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 59       | `and eax, 1`               | It keeps the bits of `eax` where the number 1 also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 60       | `mov ecx, r12d`            | It copies the number in `r12d` into `ecx`. `r12d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 61       | `and ecx, 1`               | It keeps the bits of `ecx` where the number 1 also has a 1, and sets all others to 0. Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 62       | `mov edx, eax`             | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 63       | `xor edx, ecx`             | It turns every bit of `edx` around where the number in `ecx` has a 1, and leaves the others alone. Writing to `edx` sets the upper half of `rdx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 64       | `and eax, ecx`             | It keeps the bits of `eax` where the number in `ecx` also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 65       | `.main_Full:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Full`. |
| 66       | `mov ecx, edx`             | It copies the number in `edx` into `ecx`. `edx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 67       | `xor edx, r14d`            | It turns every bit of `edx` around where the number in `r14d` has a 1, and leaves the others alone. Writing to `edx` sets the upper half of `rdx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 68       | `and ecx, r14d`            | It keeps the bits of `ecx` where the number in `r14d` also has a 1, and sets all others to 0. Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 69       | `or eax, ecx`              | It sets every bit of `eax` to 1 where the number in `ecx` has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 70       | `mov r14d, eax`            | It copies the number in `eax` into `r14d`. `eax` keeps its number, the old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 71       | `imul edx, r15d`           | It multiplies `edx` by the number in `r15d`. The product stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 72       | `or r13d, edx`             | It sets every bit of `r13d` to 1 where the number in `edx` has a 1, and leaves the others alone. Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 73       | `.main_Next:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 74       | `shr ebx, 1`               | It moves all bits of `ebx` 1 place to the right. Zeros come in at the left. That is the same as dividing by 2, and the rest is lost. Writing to `ebx` sets the upper half of `rbx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 75       | `shr r12d, 1`              | It moves all bits of `r12d` 1 place to the right. Zeros come in at the left. That is the same as dividing by 2, and the rest is lost. Writing to `r12d` sets the upper half of `r12` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 76       | `shl r15d, 1`              | It moves all bits of `r15d` 1 place to the left. Zeros come in at the right. That is the same as multiplying by 2. Writing to `r15d` sets the upper half of `r15` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 77       | `cmp r15d, BEHIND_BYTE`    | It compares the number in `r15d` (4 bytes) with the number `BEHIND_BYTE` (that is 256). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 78       | `jne .main_Half`           | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Half`. If no, it simply goes on with the next line. |
| 79       | `lea rcx, [Text]`          | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `mov edx, FIRST`           | It puts the number `FIRST` (that is 42) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 81       | `mov r8d, SECOND`          | It puts the number `SECOND` (that is 23) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 82       | `mov r9d, r13d`            | It copies the number in `r13d` into `r9d`. `r13d` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 83       | `call printf`              | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 84       | `.main_Pop_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 85       | `xor eax, eax`             | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 86       | `add rsp, 32`              | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 87       | `pop r15`                  | It takes the top number from the stack and puts it into `r15`, then `rsp` becomes 8 larger. No flag changes. |
| 88       | `pop r14`                  | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 89       | `pop r13`                  | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 90       | `pop r12`                  | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 91       | `pop rbx`                  | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 92       | `ret`                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `adder` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK007
PS> nasm -f win64 adder.asm
PS> gcc adder.obj -o adder.exe
PS> gdb -q .\adder.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7b73b1450 in main ()
(gdb) x/i $rip
=> 0x7ff7b73b1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 7 adder
```

#### Step 1 of 176, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b73b7170     140701907775856        r8  0x7d71a0           8221088              * rip    0x7ff7b73b1451     <main+1>
  rbx 0x7ff7b73b7040     140701907775552        r9  0x7d3698           8205976                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7b73b7040    0x00007ff7b73b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7b73b14e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7b73b7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7b73b1450` and is now `0x7ff7b73b1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 3b b7 f7 7f 00 00`. As a number that is `0x7ff7b73b7040`.

#### Step 2 of 176, line 47: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b73b7170     140701907775856        r8  0x7d71a0           8221088              * rip    0x7ff7b73b1453     <main+3>
  rbx 0x7ff7b73b7040     140701907775552        r9  0x7d3698           8205976                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7b73b7040
0x5ffe88:    0x00007ff7b73b10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7b73b14e0    0x00000000005ffedc
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7b73b1451` and is now `0x7ff7b73b1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 176, line 48: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1453 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b73b7170     140701907775856        r8  0x7d71a0           8221088              * rip    0x7ff7b73b1455     <main+5>
  rbx 0x7ff7b73b7040     140701907775552        r9  0x7d3698           8205976                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x00000000007cded0    0x0000000000000001
0x5ffe80:    0x00007ff7b73b7040    0x00007ff7b73b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7b73b14e0
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 8183504 (in hex `0x7cded0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff7b73b1453` and is now `0x7ff7b73b1455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `d0 de 7c 00 00 00 00 00`. As a number that is 8183504 (in hex `0x7cded0`).

#### Step 4 of 176, line 49: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1455 <main+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b73b7170     140701907775856        r8  0x7d71a0           8221088              * rip    0x7ff7b73b1457     <main+7>
  rbx 0x7ff7b73b7040     140701907775552        r9  0x7d3698           8205976                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe68           0x5ffe68               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe68:    0x0000000000000000    0x00000000007cded0
0x5ffe78:    0x0000000000000001    0x00007ff7b73b7040
0x5ffe88:    0x00007ff7b73b10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe70` becomes `0x5ffe68`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe68`. `rip` was `0x7ff7b73b1455` and is now `0x7ff7b73b1457`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe68`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 5 of 176, line 50: `push r15`

*push r15 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1457 <main+7>:    push   r15
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b73b7170     140701907775856        r8  0x7d71a0           8221088              * rip    0x7ff7b73b1459     <main+9>
  rbx 0x7ff7b73b7040     140701907775552        r9  0x7d3698           8205976                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
0x5ffe80:    0x00007ff7b73b7040    0x00007ff7b73b10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe68` becomes `0x5ffe60`. Then the number 8183376 (in hex `0x7cde50`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe68` and is now `0x5ffe60`. `rip` was `0x7ff7b73b1457` and is now `0x7ff7b73b1459`. The instruction is 2 bytes long (`41 57`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe60`, holds `50 de 7c 00 00 00 00 00`. As a number that is 8183376 (in hex `0x7cde50`).

#### Step 6 of 176, line 51: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1459 <main+9>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b73b7170     140701907775856        r8  0x7d71a0           8221088              * rip    0x7ff7b73b145d     <main+13>
  rbx 0x7ff7b73b7040     140701907775552        r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 − 32 = 6291008 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe40`. `rip` was `0x7ff7b73b1459` and is now `0x7ff7b73b145d`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 7 of 176, line 52: `mov ebx, FIRST`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b145d <main+13>:    mov    ebx,0x2a
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b73b7170     140701907775856        r8  0x7d71a0           8221088              * rip    0x7ff7b73b1462     <main+18>
* rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 42 (in hex `0x2a`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0xb73b7040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff7b73b7040` and is now `0x2a`. `rip` was `0x7ff7b73b145d` and is now `0x7ff7b73b1462`. The instruction is 5 bytes long (`bb 2a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 176, line 53: `mov r12d, SECOND`

*load the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1462 <main+18>:    mov    r12d,0x17
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b73b7170     140701907775856        r8  0x7d71a0           8221088              * rip    0x7ff7b73b1468     <main+24>
  rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 23 (in hex `0x17`) into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x17`. `rip` was `0x7ff7b73b1462` and is now `0x7ff7b73b1468`. The instruction is 6 bytes long (`41 bc 17 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 176, line 54: `xor r13d, r13d`

*the sum is 0*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1468 <main+24>:    xor    r13d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b73b7170     140701907775856        r8  0x7d71a0           8221088              * rip    0x7ff7b73b146b     <main+27>
  rbx 0x2a               42                     r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r13d`. Before, it held 8183504 (in hex `0x7cded0`).
- **Registers:**  `r13` was `0x7cded0` and is now `0x0`. `rip` was `0x7ff7b73b1468` and is now `0x7ff7b73b146b`. The instruction is 3 bytes long (`45 31 ed`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 176, line 55: `xor r14d, r14d`

*no carry yet*

```text
(gdb) x/i $rip
=> 0x7ff7b73b146b <main+27>:    xor    r14d,r14d
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b73b7170     140701907775856        r8  0x7d71a0           8221088              * rip    0x7ff7b73b146e     <main+30>
  rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r14d`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff7b73b146b` and is now `0x7ff7b73b146e`. The instruction is 3 bytes long (`45 31 f6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 176, line 56: `mov r15d, 1`

*begin at the last place*

```text
(gdb) x/i $rip
=> 0x7ff7b73b146e <main+30>:    mov    r15d,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b73b7170     140701907775856        r8  0x7d71a0           8221088              * rip    0x7ff7b73b1474     <main.main_Half>
  rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40             * r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `r15d`. That fills 4 bytes. Before, `r15d` held `0x7cde50`. That old number is gone now. `r15d` is the lower half of `r15`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r15` was `0x7cde50` and is now `0x1`. `rip` was `0x7ff7b73b146e` and is now `0x7ff7b73b1474`. The instruction is 6 bytes long (`41 bf 01 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 176, line 58: `mov eax, ebx`

*copy the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1474 <main.main_Half>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x2a               42                     r8  0x7d71a0           8221088              * rip    0x7ff7b73b1476     <main.main_Half+2>
  rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is 42 (in hex `0x2a`). Before, `eax` held `0xb73b7170`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7b73b7170` and is now `0x2a`. `rip` was `0x7ff7b73b1474` and is now `0x7ff7b73b1476`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 176, line 59: `and eax, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1476 <main.main_Half+2>:    and    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1479     <main.main_Half+5>
  rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0010 1010 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x2a` and is now `0x0`. `rip` was `0x7ff7b73b1476` and is now `0x7ff7b73b1479`. The instruction is 3 bytes long (`83 e0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 176, line 60: `mov ecx, r12d`

*copy the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1479 <main.main_Half+5>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147c     <main.main_Half+8>
  rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
* rcx 0x17               23                     r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is 23 (in hex `0x17`). Before, `ecx` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x17`. `rip` was `0x7ff7b73b1479` and is now `0x7ff7b73b147c`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 176, line 61: `and ecx, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147c <main.main_Half+8>:    and    ecx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147f     <main.main_Half+11>
  rbx 0x2a               42                     r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x7cded0           8183504                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0001 0111 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rcx` was `0x17` and is now `0x1`. `rip` was `0x7ff7b73b147c` and is now `0x7ff7b73b147f`. The instruction is 3 bytes long (`83 e1 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 176, line 62: `mov edx, eax`

*copy the first bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147f <main.main_Half+11>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1481     <main.main_Half+13>
  rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. Before, `edx` held `0x7cded0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7cded0` and is now `0x0`. `rip` was `0x7ff7b73b147f` and is now `0x7ff7b73b1481`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 176, line 63: `xor edx, ecx`

*first XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1481 <main.main_Half+13>:    xor    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1483     <main.main_Half+15>
  rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b1481` and is now `0x7ff7b73b1483`. The instruction is 2 bytes long (`31 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 176, line 64: `and eax, ecx`

*first AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1483 <main.main_Half+15>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1485     <main.main_Full>
  rbx 0x2a               42                     r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b1483` and is now `0x7ff7b73b1485`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 176, line 66: `mov ecx, edx`

*copy the result of the XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1485 <main.main_Full>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1487     <main.main_Full+2>
  rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b1485` and is now `0x7ff7b73b1487`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 176, line 67: `xor edx, r14d`

*second XOR gate, the sum bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1487 <main.main_Full+2>:    xor    edx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148a     <main.main_Full+5>
  rbx 0x2a               42                     r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b1487` and is now `0x7ff7b73b148a`. The instruction is 3 bytes long (`44 31 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 176, line 68: `and ecx, r14d`

*second AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148a <main.main_Full+5>:    and    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148d     <main.main_Full+8>
  rbx 0x2a               42                     r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b148a` and is now `0x7ff7b73b148d`. The instruction is 3 bytes long (`44 21 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 176, line 69: `or eax, ecx`

*the OR gate makes the new carry*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148d <main.main_Full+8>:    or     eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148f     <main.main_Full+10>
  rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b148d` and is now `0x7ff7b73b148f`. The instruction is 2 bytes long (`09 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 176, line 70: `mov r14d, eax`

*keep it for the next place*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148f <main.main_Full+10>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1492     <main.main_Full+13>
  rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b148f` and is now `0x7ff7b73b1492`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 176, line 71: `imul edx, r15d`

*give the bit its value*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1492 <main.main_Full+13>:    imul   edx,r15d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1496     <main.main_Full+17>
  rbx 0x2a               42                     r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 1 × 1 = 1. The result goes into `edx`.
- **Registers:**  `rip` was `0x7ff7b73b1492` and is now `0x7ff7b73b1496`. The instruction is 4 bytes long (`41 0f af d7`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 176, line 72: `or r13d, edx`

*put it into the sum*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1496 <main.main_Full+17>:    or     r13d,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1499     <main.main_Next>
  rbx 0x2a               42                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                   * r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b1496` and is now `0x7ff7b73b1499`. The instruction is 3 bytes long (`41 09 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 176, line 74: `shr ebx, 1`

*next bit of the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1499 <main.main_Next>:    shr    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149b     <main.main_Next+2>
* rbx 0x15               21                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x17               23                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0010 1010 before = 420000 0000 0000 0000 0000 0000 0001 0101 after = 21`
- **Registers:**  `rbx` was `0x2a` and is now `0x15`. `rip` was `0x7ff7b73b1499` and is now `0x7ff7b73b149b`. The instruction is 2 bytes long (`d1 eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 176, line 75: `shr r12d, 1`

*next bit of the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149b <main.main_Next+2>:    shr    r12d,1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149e     <main.main_Next+5>
  rbx 0x15               21                     r9  0x7d3698           8205976              * eflags 0x203              [ CF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x1                1                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r12d` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0001 0111 before = 230000 0000 0000 0000 0000 0000 0000 1011 after = 11`
- **Registers:**  `r12` was `0x17` and is now `0xb`. `rip` was `0x7ff7b73b149b` and is now `0x7ff7b73b149e`. The instruction is 3 bytes long (`41 d1 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 176, line 76: `shl r15d, 1`

*the next place is worth double*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149e <main.main_Next+5>:    shl    r15d,1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a1     <main.main_Next+8>
  rbx 0x15               21                     r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40             * r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r15d` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0001 before = 10000 0000 0000 0000 0000 0000 0000 0010 after = 2`
- **Registers:**  `r15` was `0x1` and is now `0x2`. `rip` was `0x7ff7b73b149e` and is now `0x7ff7b73b14a1`. The instruction is 3 bytes long (`41 d1 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 176, line 77: `cmp r15d, BEHIND_BYTE`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a1 <main.main_Next+8>:    cmp    r15d,0x100
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a8     <main.main_Next+15>
  rbx 0x15               21                     r9  0x7d3698           8205976              * eflags 0x283              [ CF SF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r15d`, which holds `2`, with the number 256 (in hex `0x100`). Secretly it subtracts: 2 − 256 = -254. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b73b14a1` and is now `0x7ff7b73b14a8`. The instruction is 7 bytes long (`41 81 ff 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 176, line 78: `jne .main_Half`

*repeat for all eight bits*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a8 <main.main_Next+15>:    jne    0x7ff7b73b1474 <main.main_Half>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1474     <main.main_Half>
  rbx 0x15               21                     r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Half`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b73b14a8` and is now `0x7ff7b73b1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 176, line 58: `mov eax, ebx`

*copy the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1474 <main.main_Half>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x15               21                     r8  0x7d71a0           8221088              * rip    0x7ff7b73b1476     <main.main_Half+2>
  rbx 0x15               21                     r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is 21 (in hex `0x15`). Before, `eax` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x15`. `rip` was `0x7ff7b73b1474` and is now `0x7ff7b73b1476`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 176, line 59: `and eax, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1476 <main.main_Half+2>:    and    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1479     <main.main_Half+5>
  rbx 0x15               21                     r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0001 0101 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x15` and is now `0x1`. `rip` was `0x7ff7b73b1476` and is now `0x7ff7b73b1479`. The instruction is 3 bytes long (`83 e0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 176, line 60: `mov ecx, r12d`

*copy the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1479 <main.main_Half+5>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147c     <main.main_Half+8>
  rbx 0x15               21                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
* rcx 0xb                11                     r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is 11 (in hex `0xb`). Before, `ecx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0xb`. `rip` was `0x7ff7b73b1479` and is now `0x7ff7b73b147c`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 176, line 61: `and ecx, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147c <main.main_Half+8>:    and    ecx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147f     <main.main_Half+11>
  rbx 0x15               21                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 1011 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rcx` was `0xb` and is now `0x1`. `rip` was `0x7ff7b73b147c` and is now `0x7ff7b73b147f`. The instruction is 3 bytes long (`83 e1 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 176, line 62: `mov edx, eax`

*copy the first bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147f <main.main_Half+11>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1481     <main.main_Half+13>
  rbx 0x15               21                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b147f` and is now `0x7ff7b73b1481`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 176, line 63: `xor edx, ecx`

*first XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1481 <main.main_Half+13>:    xor    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1483     <main.main_Half+15>
  rbx 0x15               21                     r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b1481` and is now `0x7ff7b73b1483`. The instruction is 2 bytes long (`31 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 176, line 64: `and eax, ecx`

*first AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1483 <main.main_Half+15>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1485     <main.main_Full>
  rbx 0x15               21                     r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b1483` and is now `0x7ff7b73b1485`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 176, line 66: `mov ecx, edx`

*copy the result of the XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1485 <main.main_Full>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1487     <main.main_Full+2>
  rbx 0x15               21                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
* rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `0`. Before, `ecx` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b1485` and is now `0x7ff7b73b1487`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 176, line 67: `xor edx, r14d`

*second XOR gate, the sum bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1487 <main.main_Full+2>:    xor    edx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148a     <main.main_Full+5>
  rbx 0x15               21                     r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b1487` and is now `0x7ff7b73b148a`. The instruction is 3 bytes long (`44 31 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 176, line 68: `and ecx, r14d`

*second AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148a <main.main_Full+5>:    and    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148d     <main.main_Full+8>
  rbx 0x15               21                     r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b148a` and is now `0x7ff7b73b148d`. The instruction is 3 bytes long (`44 21 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 176, line 69: `or eax, ecx`

*the OR gate makes the new carry*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148d <main.main_Full+8>:    or     eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148f     <main.main_Full+10>
  rbx 0x15               21                     r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b148d` and is now `0x7ff7b73b148f`. The instruction is 2 bytes long (`09 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 176, line 70: `mov r14d, eax`

*keep it for the next place*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148f <main.main_Full+10>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1492     <main.main_Full+13>
  rbx 0x15               21                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s… * r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `1`. Before, `r14d` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b148f` and is now `0x7ff7b73b1492`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 176, line 71: `imul edx, r15d`

*give the bit its value*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1492 <main.main_Full+13>:    imul   edx,r15d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1496     <main.main_Full+17>
  rbx 0x15               21                     r9  0x7d3698           8205976              * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 0 × 2 = 0. The result goes into `edx`.
- **Registers:**  `rip` was `0x7ff7b73b1492` and is now `0x7ff7b73b1496`. The instruction is 4 bytes long (`41 0f af d7`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 176, line 72: `or r13d, edx`

*put it into the sum*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1496 <main.main_Full+17>:    or     r13d,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1499     <main.main_Next>
  rbx 0x15               21                     r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b1496` and is now `0x7ff7b73b1499`. The instruction is 3 bytes long (`41 09 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 176, line 74: `shr ebx, 1`

*next bit of the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1499 <main.main_Next>:    shr    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149b     <main.main_Next+2>
* rbx 0xa                10                     r9  0x7d3698           8205976              * eflags 0x207              [ CF PF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0001 0101 before = 210000 0000 0000 0000 0000 0000 0000 1010 after = 10`
- **Registers:**  `rbx` was `0x15` and is now `0xa`. `rip` was `0x7ff7b73b1499` and is now `0x7ff7b73b149b`. The instruction is 2 bytes long (`d1 eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 176, line 75: `shr r12d, 1`

*next bit of the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149b <main.main_Next+2>:    shr    r12d,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149e     <main.main_Next+5>
  rbx 0xa                10                     r9  0x7d3698           8205976                eflags 0x207              [ CF PF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x2                2                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r12d` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 1011 before = 110000 0000 0000 0000 0000 0000 0000 0101 after = 5`
- **Registers:**  `r12` was `0xb` and is now `0x5`. `rip` was `0x7ff7b73b149b` and is now `0x7ff7b73b149e`. The instruction is 3 bytes long (`41 d1 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 176, line 76: `shl r15d, 1`

*the next place is worth double*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149e <main.main_Next+5>:    shl    r15d,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a1     <main.main_Next+8>
  rbx 0xa                10                     r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40             * r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r15d` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0010 before = 20000 0000 0000 0000 0000 0000 0000 0100 after = 4`
- **Registers:**  `r15` was `0x2` and is now `0x4`. `rip` was `0x7ff7b73b149e` and is now `0x7ff7b73b14a1`. The instruction is 3 bytes long (`41 d1 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 176, line 77: `cmp r15d, BEHIND_BYTE`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a1 <main.main_Next+8>:    cmp    r15d,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a8     <main.main_Next+15>
  rbx 0xa                10                     r9  0x7d3698           8205976              * eflags 0x283              [ CF SF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r15d`, which holds `4`, with the number 256 (in hex `0x100`). Secretly it subtracts: 4 − 256 = -252. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b73b14a1` and is now `0x7ff7b73b14a8`. The instruction is 7 bytes long (`41 81 ff 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 176, line 78: `jne .main_Half`

*repeat for all eight bits*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a8 <main.main_Next+15>:    jne    0x7ff7b73b1474 <main.main_Half>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1474     <main.main_Half>
  rbx 0xa                10                     r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Half`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b73b14a8` and is now `0x7ff7b73b1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 176, line 58: `mov eax, ebx`

*copy the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1474 <main.main_Half>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0xa                10                     r8  0x7d71a0           8221088              * rip    0x7ff7b73b1476     <main.main_Half+2>
  rbx 0xa                10                     r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is 10 (in hex `0xa`). Before, `eax` held `1`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0xa`. `rip` was `0x7ff7b73b1474` and is now `0x7ff7b73b1476`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 176, line 59: `and eax, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1476 <main.main_Half+2>:    and    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1479     <main.main_Half+5>
  rbx 0xa                10                     r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 1010 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x7ff7b73b1476` and is now `0x7ff7b73b1479`. The instruction is 3 bytes long (`83 e0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 176, line 60: `mov ecx, r12d`

*copy the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1479 <main.main_Half+5>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147c     <main.main_Half+8>
  rbx 0xa                10                     r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
* rcx 0x5                5                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `5`. Before, `ecx` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x5`. `rip` was `0x7ff7b73b1479` and is now `0x7ff7b73b147c`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 176, line 61: `and ecx, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147c <main.main_Half+8>:    and    ecx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147f     <main.main_Half+11>
  rbx 0xa                10                     r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0101 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rcx` was `0x5` and is now `0x1`. `rip` was `0x7ff7b73b147c` and is now `0x7ff7b73b147f`. The instruction is 3 bytes long (`83 e1 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 176, line 62: `mov edx, eax`

*copy the first bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147f <main.main_Half+11>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1481     <main.main_Half+13>
  rbx 0xa                10                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b147f` and is now `0x7ff7b73b1481`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 176, line 63: `xor edx, ecx`

*first XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1481 <main.main_Half+13>:    xor    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1483     <main.main_Half+15>
  rbx 0xa                10                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b1481` and is now `0x7ff7b73b1483`. The instruction is 2 bytes long (`31 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 176, line 64: `and eax, ecx`

*first AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1483 <main.main_Half+15>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1485     <main.main_Full>
  rbx 0xa                10                     r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b1483` and is now `0x7ff7b73b1485`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 176, line 66: `mov ecx, edx`

*copy the result of the XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1485 <main.main_Full>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1487     <main.main_Full+2>
  rbx 0xa                10                     r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b1485` and is now `0x7ff7b73b1487`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 176, line 67: `xor edx, r14d`

*second XOR gate, the sum bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1487 <main.main_Full+2>:    xor    edx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148a     <main.main_Full+5>
  rbx 0xa                10                     r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b1487` and is now `0x7ff7b73b148a`. The instruction is 3 bytes long (`44 31 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 176, line 68: `and ecx, r14d`

*second AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148a <main.main_Full+5>:    and    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148d     <main.main_Full+8>
  rbx 0xa                10                     r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b148a` and is now `0x7ff7b73b148d`. The instruction is 3 bytes long (`44 21 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 176, line 69: `or eax, ecx`

*the OR gate makes the new carry*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148d <main.main_Full+8>:    or     eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148f     <main.main_Full+10>
  rbx 0xa                10                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b148d` and is now `0x7ff7b73b148f`. The instruction is 2 bytes long (`09 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 176, line 70: `mov r14d, eax`

*keep it for the next place*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148f <main.main_Full+10>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1492     <main.main_Full+13>
  rbx 0xa                10                     r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b148f` and is now `0x7ff7b73b1492`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 176, line 71: `imul edx, r15d`

*give the bit its value*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1492 <main.main_Full+13>:    imul   edx,r15d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1496     <main.main_Full+17>
  rbx 0xa                10                     r9  0x7d3698           8205976              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 0 × 4 = 0. The result goes into `edx`.
- **Registers:**  `rip` was `0x7ff7b73b1492` and is now `0x7ff7b73b1496`. The instruction is 4 bytes long (`41 0f af d7`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 176, line 72: `or r13d, edx`

*put it into the sum*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1496 <main.main_Full+17>:    or     r13d,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1499     <main.main_Next>
  rbx 0xa                10                     r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b1496` and is now `0x7ff7b73b1499`. The instruction is 3 bytes long (`41 09 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 176, line 74: `shr ebx, 1`

*next bit of the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1499 <main.main_Next>:    shr    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149b     <main.main_Next+2>
* rbx 0x5                5                      r9  0x7d3698           8205976              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x5                5                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 1010 before = 100000 0000 0000 0000 0000 0000 0000 0101 after = 5`
- **Registers:**  `rbx` was `0xa` and is now `0x5`. `rip` was `0x7ff7b73b1499` and is now `0x7ff7b73b149b`. The instruction is 2 bytes long (`d1 eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 176, line 75: `shr r12d, 1`

*next bit of the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149b <main.main_Next+2>:    shr    r12d,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149e     <main.main_Next+5>
  rbx 0x5                5                      r9  0x7d3698           8205976              * eflags 0x203              [ CF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x4                4                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r12d` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0101 before = 50000 0000 0000 0000 0000 0000 0000 0010 after = 2`
- **Registers:**  `r12` was `0x5` and is now `0x2`. `rip` was `0x7ff7b73b149b` and is now `0x7ff7b73b149e`. The instruction is 3 bytes long (`41 d1 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 176, line 76: `shl r15d, 1`

*the next place is worth double*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149e <main.main_Next+5>:    shl    r15d,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a1     <main.main_Next+8>
  rbx 0x5                5                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40             * r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r15d` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0100 before = 40000 0000 0000 0000 0000 0000 0000 1000 after = 8`
- **Registers:**  `r15` was `0x4` and is now `0x8`. `rip` was `0x7ff7b73b149e` and is now `0x7ff7b73b14a1`. The instruction is 3 bytes long (`41 d1 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 176, line 77: `cmp r15d, BEHIND_BYTE`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a1 <main.main_Next+8>:    cmp    r15d,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a8     <main.main_Next+15>
  rbx 0x5                5                      r9  0x7d3698           8205976              * eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r15d`, which holds `8`, with the number 256 (in hex `0x100`). Secretly it subtracts: 8 − 256 = -248. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b73b14a1` and is now `0x7ff7b73b14a8`. The instruction is 7 bytes long (`41 81 ff 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 176, line 78: `jne .main_Half`

*repeat for all eight bits*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a8 <main.main_Next+15>:    jne    0x7ff7b73b1474 <main.main_Half>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1474     <main.main_Half>
  rbx 0x5                5                      r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Half`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b73b14a8` and is now `0x7ff7b73b1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 176, line 58: `mov eax, ebx`

*copy the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1474 <main.main_Half>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1476     <main.main_Half+2>
  rbx 0x5                5                      r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `5`. Before, `eax` held `1`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x5`. `rip` was `0x7ff7b73b1474` and is now `0x7ff7b73b1476`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 176, line 59: `and eax, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1476 <main.main_Half+2>:    and    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1479     <main.main_Half+5>
  rbx 0x5                5                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0101 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x5` and is now `0x1`. `rip` was `0x7ff7b73b1476` and is now `0x7ff7b73b1479`. The instruction is 3 bytes long (`83 e0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 176, line 60: `mov ecx, r12d`

*copy the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1479 <main.main_Half+5>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147c     <main.main_Half+8>
  rbx 0x5                5                      r9  0x7d3698           8205976                eflags 0x202              [ IF ]
* rcx 0x2                2                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `2`. Before, `ecx` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x2`. `rip` was `0x7ff7b73b1479` and is now `0x7ff7b73b147c`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 176, line 61: `and ecx, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147c <main.main_Half+8>:    and    ecx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147f     <main.main_Half+11>
  rbx 0x5                5                      r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0010 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rcx` was `0x2` and is now `0x0`. `rip` was `0x7ff7b73b147c` and is now `0x7ff7b73b147f`. The instruction is 3 bytes long (`83 e1 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 176, line 62: `mov edx, eax`

*copy the first bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147f <main.main_Half+11>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1481     <main.main_Half+13>
  rbx 0x5                5                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b147f` and is now `0x7ff7b73b1481`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 176, line 63: `xor edx, ecx`

*first XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1481 <main.main_Half+13>:    xor    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1483     <main.main_Half+15>
  rbx 0x5                5                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b1481` and is now `0x7ff7b73b1483`. The instruction is 2 bytes long (`31 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 176, line 64: `and eax, ecx`

*first AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1483 <main.main_Half+15>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1485     <main.main_Full>
  rbx 0x5                5                      r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b1483` and is now `0x7ff7b73b1485`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 176, line 66: `mov ecx, edx`

*copy the result of the XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1485 <main.main_Full>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1487     <main.main_Full+2>
  rbx 0x5                5                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
* rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b1485` and is now `0x7ff7b73b1487`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 176, line 67: `xor edx, r14d`

*second XOR gate, the sum bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1487 <main.main_Full+2>:    xor    edx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148a     <main.main_Full+5>
  rbx 0x5                5                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b1487` and is now `0x7ff7b73b148a`. The instruction is 3 bytes long (`44 31 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 176, line 68: `and ecx, r14d`

*second AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148a <main.main_Full+5>:    and    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148d     <main.main_Full+8>
  rbx 0x5                5                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b148a` and is now `0x7ff7b73b148d`. The instruction is 3 bytes long (`44 21 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 176, line 69: `or eax, ecx`

*the OR gate makes the new carry*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148d <main.main_Full+8>:    or     eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148f     <main.main_Full+10>
  rbx 0x5                5                      r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b148d` and is now `0x7ff7b73b148f`. The instruction is 2 bytes long (`09 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 176, line 70: `mov r14d, eax`

*keep it for the next place*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148f <main.main_Full+10>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1492     <main.main_Full+13>
  rbx 0x5                5                      r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b148f` and is now `0x7ff7b73b1492`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 176, line 71: `imul edx, r15d`

*give the bit its value*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1492 <main.main_Full+13>:    imul   edx,r15d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1496     <main.main_Full+17>
  rbx 0x5                5                      r9  0x7d3698           8205976              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 0 × 8 = 0. The result goes into `edx`.
- **Registers:**  `rip` was `0x7ff7b73b1492` and is now `0x7ff7b73b1496`. The instruction is 4 bytes long (`41 0f af d7`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 176, line 72: `or r13d, edx`

*put it into the sum*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1496 <main.main_Full+17>:    or     r13d,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1499     <main.main_Next>
  rbx 0x5                5                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b1496` and is now `0x7ff7b73b1499`. The instruction is 3 bytes long (`41 09 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 176, line 74: `shr ebx, 1`

*next bit of the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1499 <main.main_Next>:    shr    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149b     <main.main_Next+2>
* rbx 0x2                2                      r9  0x7d3698           8205976              * eflags 0x203              [ CF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0101 before = 50000 0000 0000 0000 0000 0000 0000 0010 after = 2`
- **Registers:**  `rbx` was `0x5` and is now `0x2`. `rip` was `0x7ff7b73b1499` and is now `0x7ff7b73b149b`. The instruction is 2 bytes long (`d1 eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 176, line 75: `shr r12d, 1`

*next bit of the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149b <main.main_Next+2>:    shr    r12d,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149e     <main.main_Next+5>
  rbx 0x2                2                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x8                8                      gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r12d` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0010 before = 20000 0000 0000 0000 0000 0000 0000 0001 after = 1`
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x7ff7b73b149b` and is now `0x7ff7b73b149e`. The instruction is 3 bytes long (`41 d1 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 176, line 76: `shl r15d, 1`

*the next place is worth double*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149e <main.main_Next+5>:    shl    r15d,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a1     <main.main_Next+8>
  rbx 0x2                2                      r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40             * r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r15d` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 1000 before = 80000 0000 0000 0000 0000 0000 0001 0000 after = 16`
- **Registers:**  `r15` was `0x8` and is now `0x10`. `rip` was `0x7ff7b73b149e` and is now `0x7ff7b73b14a1`. The instruction is 3 bytes long (`41 d1 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 176, line 77: `cmp r15d, BEHIND_BYTE`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a1 <main.main_Next+8>:    cmp    r15d,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a8     <main.main_Next+15>
  rbx 0x2                2                      r9  0x7d3698           8205976              * eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r15d`, which holds 16 (in hex `0x10`), with the number 256 (in hex `0x100`). Secretly it subtracts: 16 − 256 = -240. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b73b14a1` and is now `0x7ff7b73b14a8`. The instruction is 7 bytes long (`41 81 ff 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 176, line 78: `jne .main_Half`

*repeat for all eight bits*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a8 <main.main_Next+15>:    jne    0x7ff7b73b1474 <main.main_Half>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1474     <main.main_Half>
  rbx 0x2                2                      r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Half`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b73b14a8` and is now `0x7ff7b73b1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 176, line 58: `mov eax, ebx`

*copy the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1474 <main.main_Half>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1476     <main.main_Half+2>
  rbx 0x2                2                      r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `2`. Before, `eax` held `1`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x2`. `rip` was `0x7ff7b73b1474` and is now `0x7ff7b73b1476`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 176, line 59: `and eax, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1476 <main.main_Half+2>:    and    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1479     <main.main_Half+5>
  rbx 0x2                2                      r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0010 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x2` and is now `0x0`. `rip` was `0x7ff7b73b1476` and is now `0x7ff7b73b1479`. The instruction is 3 bytes long (`83 e0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 176, line 60: `mov ecx, r12d`

*copy the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1479 <main.main_Half+5>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147c     <main.main_Half+8>
  rbx 0x2                2                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b1479` and is now `0x7ff7b73b147c`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 176, line 61: `and ecx, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147c <main.main_Half+8>:    and    ecx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147f     <main.main_Half+11>
  rbx 0x2                2                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b147c` and is now `0x7ff7b73b147f`. The instruction is 3 bytes long (`83 e1 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 176, line 62: `mov edx, eax`

*copy the first bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147f <main.main_Half+11>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1481     <main.main_Half+13>
  rbx 0x2                2                      r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b147f` and is now `0x7ff7b73b1481`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 176, line 63: `xor edx, ecx`

*first XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1481 <main.main_Half+13>:    xor    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1483     <main.main_Half+15>
  rbx 0x2                2                      r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b1481` and is now `0x7ff7b73b1483`. The instruction is 2 bytes long (`31 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 176, line 64: `and eax, ecx`

*first AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1483 <main.main_Half+15>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1485     <main.main_Full>
  rbx 0x2                2                      r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b1483` and is now `0x7ff7b73b1485`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 176, line 66: `mov ecx, edx`

*copy the result of the XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1485 <main.main_Full>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1487     <main.main_Full+2>
  rbx 0x2                2                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b1485` and is now `0x7ff7b73b1487`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 176, line 67: `xor edx, r14d`

*second XOR gate, the sum bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1487 <main.main_Full+2>:    xor    edx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148a     <main.main_Full+5>
  rbx 0x2                2                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b1487` and is now `0x7ff7b73b148a`. The instruction is 3 bytes long (`44 31 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 176, line 68: `and ecx, r14d`

*second AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148a <main.main_Full+5>:    and    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148d     <main.main_Full+8>
  rbx 0x2                2                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b148a` and is now `0x7ff7b73b148d`. The instruction is 3 bytes long (`44 21 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 176, line 69: `or eax, ecx`

*the OR gate makes the new carry*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148d <main.main_Full+8>:    or     eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148f     <main.main_Full+10>
  rbx 0x2                2                      r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b148d` and is now `0x7ff7b73b148f`. The instruction is 2 bytes long (`09 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 176, line 70: `mov r14d, eax`

*keep it for the next place*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148f <main.main_Full+10>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1492     <main.main_Full+13>
  rbx 0x2                2                      r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b148f` and is now `0x7ff7b73b1492`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 176, line 71: `imul edx, r15d`

*give the bit its value*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1492 <main.main_Full+13>:    imul   edx,r15d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1496     <main.main_Full+17>
  rbx 0x2                2                      r9  0x7d3698           8205976              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 0 × 16 = 0. The result goes into `edx`.
- **Registers:**  `rip` was `0x7ff7b73b1492` and is now `0x7ff7b73b1496`. The instruction is 4 bytes long (`41 0f af d7`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 176, line 72: `or r13d, edx`

*put it into the sum*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1496 <main.main_Full+17>:    or     r13d,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1499     <main.main_Next>
  rbx 0x2                2                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b1496` and is now `0x7ff7b73b1499`. The instruction is 3 bytes long (`41 09 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 176, line 74: `shr ebx, 1`

*next bit of the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1499 <main.main_Next>:    shr    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149b     <main.main_Next+2>
* rbx 0x1                1                      r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0010 before = 20000 0000 0000 0000 0000 0000 0000 0001 after = 1`
- **Registers:**  `rbx` was `0x2` and is now `0x1`. `rip` was `0x7ff7b73b1499` and is now `0x7ff7b73b149b`. The instruction is 2 bytes long (`d1 eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 176, line 75: `shr r12d, 1`

*next bit of the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149b <main.main_Next+2>:    shr    r12d,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149e     <main.main_Next+5>
  rbx 0x1                1                      r9  0x7d3698           8205976              * eflags 0x247              [ CF PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x10               16                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r12d` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0001 before = 10000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b149b` and is now `0x7ff7b73b149e`. The instruction is 3 bytes long (`41 d1 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 176, line 76: `shl r15d, 1`

*the next place is worth double*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149e <main.main_Next+5>:    shl    r15d,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a1     <main.main_Next+8>
  rbx 0x1                1                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40             * r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r15d` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0001 0000 before = 160000 0000 0000 0000 0000 0000 0010 0000 after = 32`
- **Registers:**  `r15` was `0x10` and is now `0x20`. `rip` was `0x7ff7b73b149e` and is now `0x7ff7b73b14a1`. The instruction is 3 bytes long (`41 d1 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 176, line 77: `cmp r15d, BEHIND_BYTE`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a1 <main.main_Next+8>:    cmp    r15d,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a8     <main.main_Next+15>
  rbx 0x1                1                      r9  0x7d3698           8205976              * eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r15d`, which holds 32 (in hex `0x20`), with the number 256 (in hex `0x100`). Secretly it subtracts: 32 − 256 = -224. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b73b14a1` and is now `0x7ff7b73b14a8`. The instruction is 7 bytes long (`41 81 ff 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 176, line 78: `jne .main_Half`

*repeat for all eight bits*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a8 <main.main_Next+15>:    jne    0x7ff7b73b1474 <main.main_Half>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1474     <main.main_Half>
  rbx 0x1                1                      r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Half`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b73b14a8` and is now `0x7ff7b73b1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 176, line 58: `mov eax, ebx`

*copy the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1474 <main.main_Half>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1476     <main.main_Half+2>
  rbx 0x1                1                      r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b1474` and is now `0x7ff7b73b1476`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 176, line 59: `and eax, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1476 <main.main_Half+2>:    and    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1479     <main.main_Half+5>
  rbx 0x1                1                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b1476` and is now `0x7ff7b73b1479`. The instruction is 3 bytes long (`83 e0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 176, line 60: `mov ecx, r12d`

*copy the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1479 <main.main_Half+5>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147c     <main.main_Half+8>
  rbx 0x1                1                      r9  0x7d3698           8205976                eflags 0x202              [ IF ]
* rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `0`. Before, `ecx` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b1479` and is now `0x7ff7b73b147c`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 176, line 61: `and ecx, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147c <main.main_Half+8>:    and    ecx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147f     <main.main_Half+11>
  rbx 0x1                1                      r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b147c` and is now `0x7ff7b73b147f`. The instruction is 3 bytes long (`83 e1 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 176, line 62: `mov edx, eax`

*copy the first bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147f <main.main_Half+11>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1481     <main.main_Half+13>
  rbx 0x1                1                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b147f` and is now `0x7ff7b73b1481`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 176, line 63: `xor edx, ecx`

*first XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1481 <main.main_Half+13>:    xor    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1483     <main.main_Half+15>
  rbx 0x1                1                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b1481` and is now `0x7ff7b73b1483`. The instruction is 2 bytes long (`31 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 176, line 64: `and eax, ecx`

*first AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1483 <main.main_Half+15>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1485     <main.main_Full>
  rbx 0x1                1                      r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b1483` and is now `0x7ff7b73b1485`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 176, line 66: `mov ecx, edx`

*copy the result of the XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1485 <main.main_Full>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1487     <main.main_Full+2>
  rbx 0x1                1                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
* rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b1485` and is now `0x7ff7b73b1487`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 176, line 67: `xor edx, r14d`

*second XOR gate, the sum bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1487 <main.main_Full+2>:    xor    edx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148a     <main.main_Full+5>
  rbx 0x1                1                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rdx` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b1487` and is now `0x7ff7b73b148a`. The instruction is 3 bytes long (`44 31 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 176, line 68: `and ecx, r14d`

*second AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148a <main.main_Full+5>:    and    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148d     <main.main_Full+8>
  rbx 0x1                1                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b148a` and is now `0x7ff7b73b148d`. The instruction is 3 bytes long (`44 21 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 176, line 69: `or eax, ecx`

*the OR gate makes the new carry*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148d <main.main_Full+8>:    or     eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148f     <main.main_Full+10>
  rbx 0x1                1                      r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b148d` and is now `0x7ff7b73b148f`. The instruction is 2 bytes long (`09 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 176, line 70: `mov r14d, eax`

*keep it for the next place*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148f <main.main_Full+10>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1492     <main.main_Full+13>
  rbx 0x1                1                      r9  0x7d3698           8205976                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b148f` and is now `0x7ff7b73b1492`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 176, line 71: `imul edx, r15d`

*give the bit its value*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1492 <main.main_Full+13>:    imul   edx,r15d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1496     <main.main_Full+17>
  rbx 0x1                1                      r9  0x7d3698           8205976              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 0 × 32 = 0. The result goes into `edx`.
- **Registers:**  `rip` was `0x7ff7b73b1492` and is now `0x7ff7b73b1496`. The instruction is 4 bytes long (`41 0f af d7`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 176, line 72: `or r13d, edx`

*put it into the sum*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1496 <main.main_Full+17>:    or     r13d,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1499     <main.main_Next>
  rbx 0x1                1                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff7b73b1496` and is now `0x7ff7b73b1499`. The instruction is 3 bytes long (`41 09 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 176, line 74: `shr ebx, 1`

*next bit of the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1499 <main.main_Next>:    shr    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149b     <main.main_Next+2>
* rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x247              [ CF PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0001 before = 10000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rbx` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b1499` and is now `0x7ff7b73b149b`. The instruction is 2 bytes long (`d1 eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 176, line 75: `shr r12d, 1`

*next bit of the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149b <main.main_Next+2>:    shr    r12d,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149e     <main.main_Next+5>
  rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x20               32                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r12d` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x7ff7b73b149b` and is now `0x7ff7b73b149e`. The instruction is 3 bytes long (`41 d1 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 176, line 76: `shl r15d, 1`

*the next place is worth double*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149e <main.main_Next+5>:    shl    r15d,1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a1     <main.main_Next+8>
  rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40             * r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r15d` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0010 0000 before = 320000 0000 0000 0000 0000 0000 0100 0000 after = 64`
- **Registers:**  `r15` was `0x20` and is now `0x40`. `rip` was `0x7ff7b73b149e` and is now `0x7ff7b73b14a1`. The instruction is 3 bytes long (`41 d1 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 176, line 77: `cmp r15d, BEHIND_BYTE`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a1 <main.main_Next+8>:    cmp    r15d,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a8     <main.main_Next+15>
  rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r15d`, which holds 64 (in hex `0x40`), with the number 256 (in hex `0x100`). Secretly it subtracts: 64 − 256 = -192. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b73b14a1` and is now `0x7ff7b73b14a8`. The instruction is 7 bytes long (`41 81 ff 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 176, line 78: `jne .main_Half`

*repeat for all eight bits*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a8 <main.main_Next+15>:    jne    0x7ff7b73b1474 <main.main_Half>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1474     <main.main_Half>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Half`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b73b14a8` and is now `0x7ff7b73b1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 176, line 58: `mov eax, ebx`

*copy the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1474 <main.main_Half>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1476     <main.main_Half+2>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `1`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b1474` and is now `0x7ff7b73b1476`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 176, line 59: `and eax, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1476 <main.main_Half+2>:    and    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1479     <main.main_Half+5>
  rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b1476` and is now `0x7ff7b73b1479`. The instruction is 3 bytes long (`83 e0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 176, line 60: `mov ecx, r12d`

*copy the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1479 <main.main_Half+5>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147c     <main.main_Half+8>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `0`. Before, `ecx` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b1479` and is now `0x7ff7b73b147c`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 176, line 61: `and ecx, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147c <main.main_Half+8>:    and    ecx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147f     <main.main_Half+11>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b147c` and is now `0x7ff7b73b147f`. The instruction is 3 bytes long (`83 e1 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 176, line 62: `mov edx, eax`

*copy the first bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147f <main.main_Half+11>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1481     <main.main_Half+13>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b147f` and is now `0x7ff7b73b1481`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 176, line 63: `xor edx, ecx`

*first XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1481 <main.main_Half+13>:    xor    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1483     <main.main_Half+15>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b1481` and is now `0x7ff7b73b1483`. The instruction is 2 bytes long (`31 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 176, line 64: `and eax, ecx`

*first AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1483 <main.main_Half+15>:    and    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1485     <main.main_Full>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b1483` and is now `0x7ff7b73b1485`. The instruction is 2 bytes long (`21 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 176, line 66: `mov ecx, edx`

*copy the result of the XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1485 <main.main_Full>:    mov    ecx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1487     <main.main_Full+2>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `edx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b1485` and is now `0x7ff7b73b1487`. The instruction is 2 bytes long (`89 d1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 176, line 67: `xor edx, r14d`

*second XOR gate, the sum bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1487 <main.main_Full+2>:    xor    edx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148a     <main.main_Full+5>
  rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rdx` was `0x0` and is now `0x1`. `rip` was `0x7ff7b73b1487` and is now `0x7ff7b73b148a`. The instruction is 3 bytes long (`44 31 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 176, line 68: `and ecx, r14d`

*second AND gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148a <main.main_Full+5>:    and    ecx,r14d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148d     <main.main_Full+8>
  rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b148a` and is now `0x7ff7b73b148d`. The instruction is 3 bytes long (`44 21 f1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 176, line 69: `or eax, ecx`

*the OR gate makes the new carry*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148d <main.main_Full+8>:    or     eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b148f     <main.main_Full+10>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b148d` and is now `0x7ff7b73b148f`. The instruction is 2 bytes long (`09 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 176, line 70: `mov r14d, eax`

*keep it for the next place*

```text
(gdb) x/i $rip
=> 0x7ff7b73b148f <main.main_Full+10>:    mov    r14d,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1492     <main.main_Full+13>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s… * r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r14d`. The number is `0`. Before, `r14d` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x1` and is now `0x0`. `rip` was `0x7ff7b73b148f` and is now `0x7ff7b73b1492`. The instruction is 3 bytes long (`41 89 c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 176, line 71: `imul edx, r15d`

*give the bit its value*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1492 <main.main_Full+13>:    imul   edx,r15d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1496     <main.main_Full+17>
  rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x40               64                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It multiplies with a sign: 1 × 64 = 64. The result goes into `edx`.
- **Registers:**  `rdx` was `0x1` and is now `0x40`. `rip` was `0x7ff7b73b1492` and is now `0x7ff7b73b1496`. The instruction is 4 bytes long (`41 0f af d7`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 176, line 72: `or r13d, edx`

*put it into the sum*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1496 <main.main_Full+17>:    or     r13d,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1499     <main.main_Next>
  rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x40               64                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x41               65                     es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0100 0000 second0000 0000 0000 0000 0000 0000 0100 0001 result = 65`
- **Registers:**  `r13` was `0x1` and is now `0x41`. `rip` was `0x7ff7b73b1496` and is now `0x7ff7b73b1499`. The instruction is 3 bytes long (`41 09 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 176, line 74: `shr ebx, 1`

*next bit of the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1499 <main.main_Next>:    shr    ebx,1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149b     <main.main_Next+2>
  rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x40               64                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x41               65                     es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `ebx` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x7ff7b73b1499` and is now `0x7ff7b73b149b`. The instruction is 2 bytes long (`d1 eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 176, line 75: `shr r12d, 1`

*next bit of the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149b <main.main_Next+2>:    shr    r12d,1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b149e     <main.main_Next+5>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x40               64                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x41               65                     es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x40               64                     gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r12d` 1 place to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x7ff7b73b149b` and is now `0x7ff7b73b149e`. The instruction is 3 bytes long (`41 d1 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 176, line 76: `shl r15d, 1`

*the next place is worth double*

```text
(gdb) x/i $rip
=> 0x7ff7b73b149e <main.main_Next+5>:    shl    r15d,1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a1     <main.main_Next+8>
  rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x40               64                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x41               65                     es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40             * r15 0x80               128                    gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r15d` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0100 0000 before = 640000 0000 0000 0000 0000 0000 1000 0000 after = 128`
- **Registers:**  `r15` was `0x40` and is now `0x80`. `rip` was `0x7ff7b73b149e` and is now `0x7ff7b73b14a1`. The instruction is 3 bytes long (`41 d1 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 176, line 77: `cmp r15d, BEHIND_BYTE`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a1 <main.main_Next+8>:    cmp    r15d,0x100
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b14a8     <main.main_Next+15>
  rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x283              [ CF SF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x40               64                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x41               65                     es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x80               128                    gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r15d`, which holds 128 (in hex `0x80`), with the number 256 (in hex `0x100`). Secretly it subtracts: 128 − 256 = -128. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7b73b14a1` and is now `0x7ff7b73b14a8`. The instruction is 7 bytes long (`41 81 ff 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 176, line 78: `jne .main_Half`

*repeat for all eight bits*

```text
(gdb) x/i $rip
=> 0x7ff7b73b14a8 <main.main_Next+15>:    jne    0x7ff7b73b1474 <main.main_Half>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1474     <main.main_Half>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x40               64                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x41               65                     es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x80               128                    gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Half`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b73b14a8` and is now `0x7ff7b73b1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 176, line 58: `mov eax, ebx`

*copy the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1474 <main.main_Half>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1476     <main.main_Half+2>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x283              [ CF SF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x40               64                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x41               65                     es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x80               128                    gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b1474` and is now `0x7ff7b73b1476`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 176, line 59: `and eax, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1476 <main.main_Half+2>:    and    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1479     <main.main_Half+5>
  rbx 0x0                0                      r9  0x7d3698           8205976              * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x40               64                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x41               65                     es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x80               128                    gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b1476` and is now `0x7ff7b73b1479`. The instruction is 3 bytes long (`83 e0 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 176, line 60: `mov ecx, r12d`

*copy the second number*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1479 <main.main_Half+5>:    mov    ecx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147c     <main.main_Half+8>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x40               64                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x41               65                     es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x80               128                    gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7b73b1479` and is now `0x7ff7b73b147c`. The instruction is 3 bytes long (`44 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 176, line 61: `and ecx, 1`

*keep its last bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147c <main.main_Half+8>:    and    ecx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b147f     <main.main_Half+11>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x40               64                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x41               65                     es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x80               128                    gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b147c` and is now `0x7ff7b73b147f`. The instruction is 3 bytes long (`83 e1 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 176, line 62: `mov edx, eax`

*copy the first bit*

```text
(gdb) x/i $rip
=> 0x7ff7b73b147f <main.main_Half+11>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1481     <main.main_Half+13>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x41               65                     es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x80               128                    gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `0`. Before, `edx` held 64 (in hex `0x40`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x40` and is now `0x0`. `rip` was `0x7ff7b73b147f` and is now `0x7ff7b73b1481`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 176, line 63: `xor edx, ecx`

*first XOR gate*

```text
(gdb) x/i $rip
=> 0x7ff7b73b1481 <main.main_Half+13>:    xor    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7d71a0           8221088              * rip    0x7ff7b73b1483     <main.main_Half+15>
  rbx 0x0                0                      r9  0x7d3698           8205976                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x1ff630bfbe75     35142240288373         cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x41               65                     es     0x2b               43
  rbp 0x7ff7b73b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x80               128                    gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003e    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b73b7040    0x0000000000000001
0x5ffe60:    0x00000000007cde50    0x0000000000000000
0x5ffe70:    0x00000000007cded0    0x0000000000000001
(gdb) x/14xb 0x7ff7b73b3000
0x7ff7b73b3000 <__data_start__>:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff7b73b3008 <__data_start__+8>:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if both bits are different. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0000 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff7b73b1481` and is now `0x7ff7b73b1483`. The instruction is 2 bytes long (`31 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 150 of the 176 steps of `adder`.** You find all of them in the extra book [06-adder.pdf](../textbook/steps/06-adder.pdf).

---

[Back to Week 7](WEEK007.md)
