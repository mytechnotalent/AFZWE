# Week 65a: Every Line and Every Step in GDB

This is the second notebook of [Week 65](WEEK065.md), *Inside a Program File: The PE Format and the Linker*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `header.asm`: the source code

```nasm
;
; FILE: header.asm
;
; DESCRIPTION:
; A program that looks at its own file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern GetModuleFileNameA                                       ; gives the name of our own file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MOST                          equ 4096                          ; how much of the file we read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Mode_Read:
  db        "rb", 0                                             ; read bytes
Text:
  db        "%c%c, %c%c, machine %04X", 10, 0                   ; line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bytes:
  resb      MOST                                                ; the beginning of the file
Path:
  resb      260                                                 ; name of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the beginning of its own file.
;
; @details The system knows where the file lies.
;
; @param   None
; @retval  eax  how many bytes were read
;
Load_Myself:
.Load_Myself_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ecx, ecx                                            ; place 1: 0 means this program
  lea       rdx, [Path]                                         ; place 2: room for the name
  mov       r8d, 260                                            ; place 3: size of the room
  call      GetModuleFileNameA                                  ; ask Windows
  lea       rcx, [Path]                                         ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Bytes]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, MOST                                           ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read the beginning
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.Load_Myself_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first signs of its own file.
;
; @details These bytes tell the system what kind of file it is.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; 32 bytes and places 5 and 6
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  mov       r10d, [rbx+0x3C]                                    ; place of the header
  add       r10, rbx                                            ; address of the header
  movzx     edx, byte [rbx]                                     ; load the letter M
  movzx     r8d, byte [rbx+1]                                   ; load the letter Z
  movzx     r9d, byte [r10]                                     ; load the letter P
  movzx     eax, byte [r10+1]                                   ; load the letter E
  mov       [rsp+32], rax                                       ; place 5
  movzx     eax, word [r10+4]                                   ; load the kind of processor
  mov       [rsp+40], rax                                       ; place 6
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                               | **What it does**                                             |
| -------- | -------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                          | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern fclose`                        | `fclose` is not in this file. The linker finds it in a library. |
| 15       | `extern fopen`                         | `fopen` is not in this file. The linker finds it in a library. |
| 16       | `extern fread`                         | `fread` is not in this file. The linker finds it in a library. |
| 17       | `extern GetModuleFileNameA`            | `GetModuleFileNameA` is not in this file. The linker finds it in a library. |
| 18       | `extern printf`                        | `printf` is not in this file. The linker finds it in a library. |
| 20       | `global main`                          | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `MOST equ 4096`                        | It gives a number a name: `MOST` means `4096` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `section .data`                        | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `Mode_Read:`                           | A name for the memory that follows. In the code, `Mode_Read` is the address of its first byte, and `[Mode_Read]` is what lies there. |
| 30       | `db "rb", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Text:`                                | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 32       | `db "%c%c, %c%c, machine %04X", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `section .bss`                         | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 39       | `Bytes:`                               | A name for the memory that follows. In the code, `Bytes` is the address of its first byte, and `[Bytes]` is what lies there. |
| 40       | `resb MOST`                            | It reserves room in memory: `MOST` times 1 byte. It is 0 when the program starts. |
| 41       | `Path:`                                | A name for the memory that follows. In the code, `Path` is the address of its first byte, and `[Path]` is what lies there. |
| 42       | `resb 260`                             | It reserves room in memory: `260` times 1 byte. It is 0 when the program starts. |
| 48       | `section .text`                        | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 58       | `Load_Myself:`                         | The function `Load_Myself` begins here. What it does: Reads the beginning of its own file. |
| 59       | `.Load_Myself_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Load_Myself_Push_Registers`. |
| 60       | `push rbx`                             | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 61       | `sub rsp, 32`                          | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 62       | `xor ecx, ecx`                         | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 63       | `lea rdx, [Path]`                      | It works out the address of `Path` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `mov r8d, 260`                         | It puts the number 260 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 65       | `call GetModuleFileNameA`              | It calls the function `GetModuleFileNameA`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `GetModuleFileNameA`. When `GetModuleFileNameA` is done, its `ret` comes back to the next line. What `GetModuleFileNameA` does: gives the name of our own file. |
| 66       | `lea rcx, [Path]`                      | It works out the address of `Path` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `lea rdx, [Mode_Read]`                 | It works out the address of `Mode_Read` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `call fopen`                           | It calls the function `fopen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fopen`. When `fopen` is done, its `ret` comes back to the next line. What `fopen` does: opens a file. |
| 69       | `mov rbx, rax`                         | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 70       | `lea rcx, [Bytes]`                     | It works out the address of `Bytes` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `mov edx, 1`                           | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 72       | `mov r8d, MOST`                        | It puts the number `MOST` (that is 4096) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 73       | `mov r9, rbx`                          | It copies the number in `rbx` into `r9`. `rbx` keeps its number, the old number in `r9` is gone. No flag changes. |
| 74       | `call fread`                           | It calls the function `fread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fread`. When `fread` is done, its `ret` comes back to the next line. What `fread` does: reads bytes from a file. |
| 75       | `mov rcx, rbx`                         | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 76       | `call fclose`                          | It calls the function `fclose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fclose`. When `fclose` is done, its `ret` comes back to the next line. What `fclose` does: closes a file. |
| 77       | `.Load_Myself_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Load_Myself_Pop_Registers`. |
| 78       | `add rsp, 32`                          | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 79       | `pop rbx`                              | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 80       | `ret`                                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 90       | `main:`                                | The function `main` begins here. What it does: Shows the first signs of its own file. |
| 91       | `.main_Push_Registers:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 92       | `push rbx`                             | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 93       | `sub rsp, 48`                          | It makes `rsp` 48 smaller. That takes 48 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 94       | `call Load_Myself`                     | It calls the function `Load_Myself`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Myself`. When `Load_Myself` is done, its `ret` comes back to the next line. What `Load_Myself` does: Reads the beginning of its own file. |
| 95       | `lea rbx, [Bytes]`                     | It works out the address of `Bytes` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 96       | `mov r10d, [rbx+0x3C]`                 | It goes to the memory at the address in `rbx` plus 0x3C, reads 4 bytes and copies them into `r10d`. The memory keeps its number. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 97       | `add r10, rbx`                         | It adds the number in `rbx` to `r10` (8 bytes). The sum stays in `r10`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 98       | `movzx edx, byte [rbx]`                | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 99       | `movzx r8d, byte [rbx+1]`              | It copies the number in memory at the address in `rbx` plus 1 (1 byte) into the larger register `r8d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 100      | `movzx r9d, byte [r10]`                | It copies the number in memory at the address in `r10` (1 byte) into the larger register `r9d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 101      | `movzx eax, byte [r10+1]`              | It copies the number in memory at the address in `r10` plus 1 (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 102      | `mov [rsp+32], rax`                    | It copies the number in `rax` into the memory at the address in `rsp` plus 32 (8 bytes). The old number there is gone. No flag changes. |
| 103      | `movzx eax, word [r10+4]`              | It copies the number in memory at the address in `r10` plus 4 (2 bytes) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 104      | `mov [rsp+40], rax`                    | It copies the number in `rax` into the memory at the address in `rsp` plus 40 (8 bytes). The old number there is gone. No flag changes. |
| 105      | `lea rcx, [Text]`                      | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 106      | `call printf`                          | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 107      | `.main_Pop_Registers:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 108      | `xor eax, eax`                         | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 109      | `add rsp, 48`                          | It adds 48 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 110      | `pop rbx`                              | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 111      | `ret`                                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `header` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK065
PS> nasm -f win64 header.asm
PS> gcc header.obj -o header.exe
PS> gdb -q .\header.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6388d14a7 in main ()
(gdb) x/i $rip
=> 0x7ff6388d14a7 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 65 header
```

#### Step 1 of 39, line 92: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6388d14a7 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6388d8290     140695487480464        r8  0x807280           8417920              * rip    0x7ff6388d14a8     <main+1>
  rbx 0x7ff6388d8150     140695487480144        r9  0x803858           8403032                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x30a47dd3413f     53483043766591         cs     0x33               51
  rdx 0x7fdf60           8380256                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6388d1500
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6388d8150` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6388d14a7` and is now `0x7ff6388d14a8`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `50 81 8d 38 f6 7f 00 00`. As a number that is `0x7ff6388d8150`.

#### Step 2 of 39, line 93: `sub rsp, 48`

*32 bytes and places 5 and 6*

```text
(gdb) x/i $rip
=> 0x7ff6388d14a8 <main+1>:    sub    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x7ff6388d8290     140695487480464        r8  0x807280           8417920              * rip    0x7ff6388d14ac     <main+5>
  rbx 0x7ff6388d8150     140695487480144        r9  0x803858           8403032                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x30a47dd3413f     53483043766591         cs     0x33               51
  rdx 0x7fdf60           8380256                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6388d8150
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 48 = 6291024 and puts the result into `rsp`. It makes room on the stack: 48 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe50`. `rip` was `0x7ff6388d14a8` and is now `0x7ff6388d14ac`. The instruction is 4 bytes long (`48 83 ec 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 39, line 94: `call Load_Myself`

*read the file*

```text
(gdb) x/i $rip
=> 0x7ff6388d14ac <main+5>:    call   0x7ff6388d1450 <Load_Myself.Load_Myself_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6388d8290     140695487480464        r8  0x807280           8417920              * rip    0x7ff6388d1450     <Load_Myself.Load_M…
  rbx 0x7ff6388d8150     140695487480144        r9  0x803858           8403032                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x30a47dd3413f     53483043766591         cs     0x33               51
  rdx 0x7fdf60           8380256                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6388d14b1    0x00007ff6388d8150
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6388d8150    0x00007ff6388d8150
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6388d14b1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Load_Myself`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6388d14ac` and is now `0x7ff6388d1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `b1 14 8d 38 f6 7f 00 00`. As a number that is `0x7ff6388d14b1`.

#### Step 4 of 39, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6388d1450 <Load_Myself.Load_Myself_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6388d8290     140695487480464        r8  0x807280           8417920              * rip    0x7ff6388d1451     <Load_Myself.Load_M…
  rbx 0x7ff6388d8150     140695487480144        r9  0x803858           8403032                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x30a47dd3413f     53483043766591         cs     0x33               51
  rdx 0x7fdf60           8380256                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6388d8150
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number `0x7ff6388d8150` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff6388d1450` and is now `0x7ff6388d1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `50 81 8d 38 f6 7f 00 00`. As a number that is `0x7ff6388d8150`.

#### Step 5 of 39, line 61: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6388d1451 <Load_Myself.Load_Myself_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6388d8290     140695487480464        r8  0x807280           8417920              * rip    0x7ff6388d1455     <Load_Myself.Load_M…
  rbx 0x7ff6388d8150     140695487480144        r9  0x803858           8403032              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x30a47dd3413f     53483043766591         cs     0x33               51
  rdx 0x7fdf60           8380256                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff6388d1451` and is now `0x7ff6388d1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 6 of 39, line 62: `xor ecx, ecx`

*place 1: 0 means this program*

```text
(gdb) x/i $rip
=> 0x7ff6388d1455 <Load_Myself.Load_Myself_Push_Registers+5>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6388d8290     140695487480464        r8  0x807280           8417920              * rip    0x7ff6388d1457     <Load_Myself.Load_M…
  rbx 0x7ff6388d8150     140695487480144        r9  0x803858           8403032              * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x30a47dd3413f     53483043766591         cs     0x33               51
  rdx 0x7fdf60           8380256                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held `1`.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff6388d1455` and is now `0x7ff6388d1457`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 39, line 63: `lea rdx, [Path]`

*place 2: room for the name*

```text
(gdb) x/i $rip
=> 0x7ff6388d1457 <Load_Myself.Load_Myself_Push_Registers+7>:    lea    rdx,[rip+0x6bd2]        # 0x7ff6388d8030 <Path>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6388d8290     140695487480464        r8  0x807280           8417920              * rip    0x7ff6388d145e     <Load_Myself.Load_M…
  rbx 0x7ff6388d8150     140695487480144        r9  0x803858           8403032                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x30a47dd3413f     53483043766591         cs     0x33               51
* rdx 0x7ff6388d8030     140695487479856        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6388d8030` goes into `rdx`.
- **Registers:**  `rdx` was `0x7fdf60` and is now `0x7ff6388d8030`. `rip` was `0x7ff6388d1457` and is now `0x7ff6388d145e`. The instruction is 7 bytes long (`48 8d 15 d2 6b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 39, line 64: `mov r8d, 260`

*place 3: size of the room*

```text
(gdb) x/i $rip
=> 0x7ff6388d145e <Load_Myself.Load_Myself_Push_Registers+14>:    mov    r8d,0x104
(gdb) stepi
(gdb) info registers
  rax 0x7ff6388d8290     140695487480464      * r8  0x104              260                  * rip    0x7ff6388d1464     <Load_Myself.Load_M…
  rbx 0x7ff6388d8150     140695487480144        r9  0x803858           8403032                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x30a47dd3413f     53483043766591         cs     0x33               51
  rdx 0x7ff6388d8030     140695487479856        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It puts the number 260 (in hex `0x104`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x807280`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x807280` and is now `0x104`. `rip` was `0x7ff6388d145e` and is now `0x7ff6388d1464`. The instruction is 6 bytes long (`41 b8 04 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 39, line 65: `call GetModuleFileNameA`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff6388d1464 <Load_Myself.Load_Myself_Push_Registers+20>:    call   0x7ff6388d28f8 <GetModuleFileNameA>
(gdb) nexti
(gdb) info registers
* rax 0x3e               62                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d1469     <Load_Myself.Load_M…
  rbx 0x7ff6388d8150     140695487480144      * r9  0x803980           8403328              * eflags 0x206              [ PF IF ]
* rcx 0x7f0000           8323072              * r10 0x7f0000           8323072                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffe00           6290944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff6388d8150    0x0000000000000001
0x5ffe30:    0x00007ffd00000104    0x000000000000003f
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `GetModuleFileNameA`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 62 (in hex `0x3e`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6388d8290` and is now `0x3e`. `rcx` was `0x0` and is now `0x7f0000`. `rdx` was `0x7ff6388d8030` and is now `0x10000`. `r8` was `0x104` and is now `0x7ffffffffffffffc`. `r9` was `0x803858` and is now `0x803980`. `r10` was `0x30a47dd3413f` and is now `0x7f0000`. `r11` was `0x5ffe88` and is now `0x5ffe00`. `rip` was `0x7ff6388d1464` and is now `0x7ff6388d1469`. The instruction is 5 bytes long (`e8 8f 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 39, line 66: `lea rcx, [Path]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff6388d1469 <Load_Myself.Load_Myself_Push_Registers+25>:    lea    rcx,[rip+0x6bc0]        # 0x7ff6388d8030 <Path>
(gdb) stepi
(gdb) info registers
  rax 0x3e               62                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d1470     <Load_Myself.Load_M…
  rbx 0x7ff6388d8150     140695487480144        r9  0x803980           8403328                eflags 0x206              [ PF IF ]
* rcx 0x7ff6388d8030     140695487479856        r10 0x7f0000           8323072                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffe00           6290944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff6388d8150    0x0000000000000001
0x5ffe30:    0x00007ffd00000104    0x000000000000003f
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6388d8030` goes into `rcx`.
- **Registers:**  `rcx` was `0x7f0000` and is now `0x7ff6388d8030`. `rip` was `0x7ff6388d1469` and is now `0x7ff6388d1470`. The instruction is 7 bytes long (`48 8d 0d c0 6b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 39, line 67: `lea rdx, [Mode_Read]`

*load address of the way*

```text
(gdb) x/i $rip
=> 0x7ff6388d1470 <Load_Myself.Load_Myself_Push_Registers+32>:    lea    rdx,[rip+0x1b89]        # 0x7ff6388d3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3e               62                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d1477     <Load_Myself.Load_M…
  rbx 0x7ff6388d8150     140695487480144        r9  0x803980           8403328                eflags 0x206              [ PF IF ]
  rcx 0x7ff6388d8030     140695487479856        r10 0x7f0000           8323072                cs     0x33               51
* rdx 0x7ff6388d3000     140695487459328        r11 0x5ffe00           6290944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff6388d8150    0x0000000000000001
0x5ffe30:    0x00007ffd00000104    0x000000000000003f
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6388d3000` goes into `rdx`. This is the address of `Mode_Read`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff6388d3000`. `rip` was `0x7ff6388d1470` and is now `0x7ff6388d1477`. The instruction is 7 bytes long (`48 8d 15 89 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 39, line 68: `call fopen`

*open the file*

```text
(gdb) x/i $rip
=> 0x7ff6388d1477 <Load_Myself.Load_Myself_Push_Registers+39>:    call   0x7ff6388d27d8 <fopen>
(gdb) nexti
(gdb) info registers
* rax 0x803980           8403328                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d147c     <Load_Myself.Load_M…
  rbx 0x7ff6388d8150     140695487480144      * r9  0x803a10           8403472                eflags 0x206              [ PF IF ]
* rcx 0x1                1                      r10 0x7f0000           8323072                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcf0           6290672                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000803980    0x00007ff6388d8150
0x5ffe30:    0x0000000000000001    0x0000000000803980
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `fopen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 8403328 (in hex `0x803980`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3e` and is now `0x803980`. `rcx` was `0x7ff6388d8030` and is now `0x1`. `rdx` was `0x7ff6388d3000` and is now `0x10000`. `r9` was `0x803980` and is now `0x803a10`. `r11` was `0x5ffe00` and is now `0x5ffcf0`. `rip` was `0x7ff6388d1477` and is now `0x7ff6388d147c`. The instruction is 5 bytes long (`e8 5c 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 39, line 69: `mov rbx, rax`

*keep the file*

```text
(gdb) x/i $rip
=> 0x7ff6388d147c <Load_Myself.Load_Myself_Push_Registers+44>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x803980           8403328                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d147f     <Load_Myself.Load_M…
* rbx 0x803980           8403328                r9  0x803a10           8403472                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x7f0000           8323072                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcf0           6290672                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000803980    0x00007ff6388d8150
0x5ffe30:    0x0000000000000001    0x0000000000803980
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 8403328 (in hex `0x803980`). Before, `rbx` held `0x7ff6388d8150`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff6388d8150` and is now `0x803980`. `rip` was `0x7ff6388d147c` and is now `0x7ff6388d147f`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 39, line 70: `lea rcx, [Bytes]`

*place 1: address in memory*

```text
(gdb) x/i $rip
=> 0x7ff6388d147f <Load_Myself.Load_Myself_Push_Registers+47>:    lea    rcx,[rip+0x5baa]        # 0x7ff6388d7030 <Bytes>
(gdb) stepi
(gdb) info registers
  rax 0x803980           8403328                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d1486     <Load_Myself.Load_M…
  rbx 0x803980           8403328                r9  0x803a10           8403472                eflags 0x206              [ PF IF ]
* rcx 0x7ff6388d7030     140695487475760        r10 0x7f0000           8323072                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcf0           6290672                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000803980    0x00007ff6388d8150
0x5ffe30:    0x0000000000000001    0x0000000000803980
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6388d7030` goes into `rcx`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6388d7030`. `rip` was `0x7ff6388d147f` and is now `0x7ff6388d1486`. The instruction is 7 bytes long (`48 8d 0d aa 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 39, line 71: `mov edx, 1`

*place 2: bytes of one thing*

```text
(gdb) x/i $rip
=> 0x7ff6388d1486 <Load_Myself.Load_Myself_Push_Registers+54>:    mov    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x803980           8403328                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d148b     <Load_Myself.Load_M…
  rbx 0x803980           8403328                r9  0x803a10           8403472                eflags 0x206              [ PF IF ]
  rcx 0x7ff6388d7030     140695487475760        r10 0x7f0000           8323072                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffcf0           6290672                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000803980    0x00007ff6388d8150
0x5ffe30:    0x0000000000000001    0x0000000000803980
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It puts the number `1` into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff6388d1486` and is now `0x7ff6388d148b`. The instruction is 5 bytes long (`ba 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 39, line 72: `mov r8d, MOST`

*place 3: how many things*

```text
(gdb) x/i $rip
=> 0x7ff6388d148b <Load_Myself.Load_Myself_Push_Registers+59>:    mov    r8d,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x803980           8403328              * r8  0x1000             4096                 * rip    0x7ff6388d1491     <Load_Myself.Load_M…
  rbx 0x803980           8403328                r9  0x803a10           8403472                eflags 0x206              [ PF IF ]
  rcx 0x7ff6388d7030     140695487475760        r10 0x7f0000           8323072                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffcf0           6290672                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000803980    0x00007ff6388d8150
0x5ffe30:    0x0000000000000001    0x0000000000803980
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1000`. `rip` was `0x7ff6388d148b` and is now `0x7ff6388d1491`. The instruction is 6 bytes long (`41 b8 00 10 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 39, line 73: `mov r9, rbx`

*place 4: the file*

```text
(gdb) x/i $rip
=> 0x7ff6388d1491 <Load_Myself.Load_Myself_Push_Registers+65>:    mov    r9,rbx
(gdb) stepi
(gdb) info registers
  rax 0x803980           8403328                r8  0x1000             4096                 * rip    0x7ff6388d1494     <Load_Myself.Load_M…
  rbx 0x803980           8403328              * r9  0x803980           8403328                eflags 0x206              [ PF IF ]
  rcx 0x7ff6388d7030     140695487475760        r10 0x7f0000           8323072                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffcf0           6290672                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000803980    0x00007ff6388d8150
0x5ffe30:    0x0000000000000001    0x0000000000803980
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `r9`. The number is 8403328 (in hex `0x803980`). Before, `r9` held `0x803a10`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0x803a10` and is now `0x803980`. `rip` was `0x7ff6388d1491` and is now `0x7ff6388d1494`. The instruction is 3 bytes long (`49 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 39, line 74: `call fread`

*read the beginning*

```text
(gdb) x/i $rip
=> 0x7ff6388d1494 <Load_Myself.Load_Myself_Push_Registers+68>:    call   0x7ff6388d27e0 <fread>
(gdb) nexti
(gdb) info registers
* rax 0x1000             4096                 * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d1499     <Load_Myself.Load_M…
  rbx 0x803980           8403328              * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000803980    0x00007ff6388d8150
0x5ffe30:    0x0000000000000001    0x0000000000803980
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `fread`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 4096 (in hex `0x1000`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x803980` and is now `0x1000`. `rcx` was `0x7ff6388d7030` and is now `0x0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x1000` and is now `0x7ffffffffffffffc`. `r9` was `0x803980` and is now `0x0`. `r10` was `0x7f0000` and is now `0x0`. `r11` was `0x5ffcf0` and is now `0x246`. `rip` was `0x7ff6388d1494` and is now `0x7ff6388d1499`. The instruction is 5 bytes long (`e8 47 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 39, line 75: `mov rcx, rbx`

*load the file*

```text
(gdb) x/i $rip
=> 0x7ff6388d1499 <Load_Myself.Load_Myself_Push_Registers+73>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1000             4096                   r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d149c     <Load_Myself.Load_M…
  rbx 0x803980           8403328                r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x803980           8403328                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000803980    0x00007ff6388d8150
0x5ffe30:    0x0000000000000001    0x0000000000803980
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 8403328 (in hex `0x803980`). Before, `rcx` held `0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x0` and is now `0x803980`. `rip` was `0x7ff6388d1499` and is now `0x7ff6388d149c`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 39, line 76: `call fclose`

*close it*

```text
(gdb) x/i $rip
=> 0x7ff6388d149c <Load_Myself.Load_Myself_Push_Registers+76>:    call   0x7ff6388d27d0 <fclose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d14a1     <Load_Myself.Load_M…
  rbx 0x803980           8403328                r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000803980    0x00007ff6388d8150
0x5ffe30:    0x0000000000000001    0x0000000000803980
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `fclose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1000` and is now `0x0`. `rcx` was `0x803980` and is now `0x5ffdd0`. `rip` was `0x7ff6388d149c` and is now `0x7ff6388d14a1`. The instruction is 5 bytes long (`e8 2f 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 39, line 78: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6388d14a1 <Load_Myself.Load_Myself_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d14a5     <Load_Myself.Load_M…
  rbx 0x803980           8403328                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff6388d8150    0x00007ff6388d14b1
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6388d8150
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff6388d14a1` and is now `0x7ff6388d14a5`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 39, line 79: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6388d14a5 <Load_Myself.Load_Myself_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d14a6     <Load_Myself.Load_M…
* rbx 0x7ff6388d8150     140695487480144        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6388d14b1    0x00007ff6388d8150
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6388d8150    0x00007ff6388d8150
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6388d8150`. Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rbx` was `0x803980` and is now `0x7ff6388d8150`. `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff6388d14a5` and is now `0x7ff6388d14a6`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `50 81 8d 38 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 39, line 80: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6388d14a6 <Load_Myself.Load_Myself_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d14b1     <main+10>
  rbx 0x7ff6388d8150     140695487480144        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6388d8150
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6388d14b1`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff6388d14a6` and is now `0x7ff6388d14b1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `b1 14 8d 38 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 39, line 95: `lea rbx, [Bytes]`

*load address of the bytes*

```text
(gdb) x/i $rip
=> 0x7ff6388d14b1 <main+10>:    lea    rbx,[rip+0x5b78]        # 0x7ff6388d7030 <Bytes>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d14b8     <main+17>
* rbx 0x7ff6388d7030     140695487475760        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6388d8150
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6388d7030` goes into `rbx`.
- **Registers:**  `rbx` was `0x7ff6388d8150` and is now `0x7ff6388d7030`. `rip` was `0x7ff6388d14b1` and is now `0x7ff6388d14b8`. The instruction is 7 bytes long (`48 8d 1d 78 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 39, line 96: `mov r10d, [rbx+0x3C]`

*place of the header*

```text
(gdb) x/i $rip
=> 0x7ff6388d14b8 <main+17>:    mov    r10d,DWORD PTR [rbx+0x3c]
(gdb) x/4xb 0x7ff6388d706c
0x7ff6388d706c <Bytes+60>:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d14bc     <main+21>
  rbx 0x7ff6388d7030     140695487475760        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896              * r10 0x80               128                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6388d8150
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/4xb 0x7ff6388d706c
0x7ff6388d706c <Bytes+60>:    0x80    0x00    0x00    0x00
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6388d7030`. It calculates `rbx+0x3c` and gets `0x7ff6388d706c`. It copies 4 bytes from the memory at `[rbx+0x3C]` into `r10d`. The number is 128 (in hex `0x80`). Before, `r10d` held `0`. That old number is gone now. The memory at `[rbx+0x3C]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x80`. `rip` was `0x7ff6388d14b8` and is now `0x7ff6388d14bc`. The instruction is 4 bytes long (`44 8b 53 3c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6388d706c`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 26 of 39, line 97: `add r10, rbx`

*address of the header*

```text
(gdb) x/i $rip
=> 0x7ff6388d14bc <main+21>:    add    r10,rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d14bf     <main+24>
  rbx 0x7ff6388d7030     140695487475760        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896              * r10 0x7ff6388d70b0     140695487475888        cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6388d8150
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `r10` held 128 (in hex `0x80`). `rbx` holds `0x7ff6388d7030`. The processor calculates 128 + 0x7ff6388d7030 = 0x7ff6388d70b0 and puts the result into `r10`.
- **Registers:**  `r10` was `0x80` and is now `0x7ff6388d70b0`. `rip` was `0x7ff6388d14bc` and is now `0x7ff6388d14bf`. The instruction is 3 bytes long (`49 01 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 39, line 98: `movzx edx, byte [rbx]`

*load the letter M*

```text
(gdb) x/i $rip
=> 0x7ff6388d14bf <main+24>:    movzx  edx,BYTE PTR [rbx]
(gdb) x/1xb 0x7ff6388d7030
0x7ff6388d7030 <Bytes>:    0x4d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d14c2     <main+27>
  rbx 0x7ff6388d7030     140695487475760        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ff6388d70b0     140695487475888        cs     0x33               51
* rdx 0x4d               77                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6388d8150
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/1xb 0x7ff6388d7030
0x7ff6388d7030 <Bytes>:    0x4d
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6388d7030`. That is the address: `0x7ff6388d7030`. It takes the small number 77 (in hex `0x4d`) from the memory at `[rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 77 (in hex `0x4d`).
- **Registers:**  `rdx` was `0x10000` and is now `0x4d`. `rip` was `0x7ff6388d14bf` and is now `0x7ff6388d14c2`. The instruction is 3 bytes long (`0f b6 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6388d7030`: `4d`. The lowest byte stands first. Reading does not change them.

#### Step 28 of 39, line 99: `movzx r8d, byte [rbx+1]`

*load the letter Z*

```text
(gdb) x/i $rip
=> 0x7ff6388d14c2 <main+27>:    movzx  r8d,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x7ff6388d7031
0x7ff6388d7031 <Bytes+1>:    0x5a
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x5a               90                   * rip    0x7ff6388d14c7     <main+32>
  rbx 0x7ff6388d7030     140695487475760        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ff6388d70b0     140695487475888        cs     0x33               51
  rdx 0x4d               77                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6388d8150
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/1xb 0x7ff6388d7031
0x7ff6388d7031 <Bytes+1>:    0x5a
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6388d7030`. It calculates `rbx+0x1` and gets `0x7ff6388d7031`. It takes the small number 90 (in hex `0x5a`) from the memory at `[rbx+1]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is 90 (in hex `0x5a`).
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x5a`. `rip` was `0x7ff6388d14c2` and is now `0x7ff6388d14c7`. The instruction is 5 bytes long (`44 0f b6 43 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6388d7031`: `5a`. The lowest byte stands first. Reading does not change them.

#### Step 29 of 39, line 100: `movzx r9d, byte [r10]`

*load the letter P*

```text
(gdb) x/i $rip
=> 0x7ff6388d14c7 <main+32>:    movzx  r9d,BYTE PTR [r10]
(gdb) x/1xb 0x7ff6388d70b0
0x7ff6388d70b0 <Bytes+128>:    0x50
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5a               90                   * rip    0x7ff6388d14cb     <main+36>
  rbx 0x7ff6388d7030     140695487475760      * r9  0x50               80                     eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ff6388d70b0     140695487475888        cs     0x33               51
  rdx 0x4d               77                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6388d8150
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/1xb 0x7ff6388d70b0
0x7ff6388d70b0 <Bytes+128>:    0x50
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff6388d70b0`. That is the address: `0x7ff6388d70b0`. It takes the small number 80 (in hex `0x50`) from the memory at `[r10]` (1 byte) and puts it into the larger `r9d` (4 bytes). The new upper bits are filled with 0. The result is 80 (in hex `0x50`).
- **Registers:**  `r9` was `0x0` and is now `0x50`. `rip` was `0x7ff6388d14c7` and is now `0x7ff6388d14cb`. The instruction is 4 bytes long (`45 0f b6 0a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6388d70b0`: `50`. The lowest byte stands first. Reading does not change them.

#### Step 30 of 39, line 101: `movzx eax, byte [r10+1]`

*load the letter E*

```text
(gdb) x/i $rip
=> 0x7ff6388d14cb <main+36>:    movzx  eax,BYTE PTR [r10+0x1]
(gdb) x/1xb 0x7ff6388d70b1
0x7ff6388d70b1 <Bytes+129>:    0x45
(gdb) stepi
(gdb) info registers
* rax 0x45               69                     r8  0x5a               90                   * rip    0x7ff6388d14d0     <main+41>
  rbx 0x7ff6388d7030     140695487475760        r9  0x50               80                     eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ff6388d70b0     140695487475888        cs     0x33               51
  rdx 0x4d               77                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6388d8150
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/1xb 0x7ff6388d70b1
0x7ff6388d70b1 <Bytes+129>:    0x45
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff6388d70b0`. It calculates `r10+0x1` and gets `0x7ff6388d70b1`. It takes the small number 69 (in hex `0x45`) from the memory at `[r10+1]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 69 (in hex `0x45`).
- **Registers:**  `rax` was `0x0` and is now `0x45`. `rip` was `0x7ff6388d14cb` and is now `0x7ff6388d14d0`. The instruction is 5 bytes long (`41 0f b6 42 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6388d70b1`: `45`. The lowest byte stands first. Reading does not change them.

#### Step 31 of 39, line 102: `mov [rsp+32], rax`

*place 5*

```text
(gdb) x/i $rip
=> 0x7ff6388d14d0 <main+41>:    mov    QWORD PTR [rsp+0x20],rax
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0xa0    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x45               69                     r8  0x5a               90                   * rip    0x7ff6388d14d5     <main+46>
  rbx 0x7ff6388d7030     140695487475760        r9  0x50               80                     eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ff6388d70b0     140695487475888        cs     0x33               51
  rdx 0x4d               77                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000045    0x00007ff6388d8150
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x45    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x20` and gets `0x5ffe70`. It copies 8 bytes from `rax` into the memory at `[rsp+32]`. The number is 69 (in hex `0x45`). Before, the memory at `[rsp+32]` held `0x5ffea0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6388d14d0` and is now `0x7ff6388d14d5`. The instruction is 5 bytes long (`48 89 44 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `a0 fe 5f 00 00 00 00 00` and are now `45 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 69 (in hex `0x45`).

#### Step 32 of 39, line 103: `movzx eax, word [r10+4]`

*load the kind of processor*

```text
(gdb) x/i $rip
=> 0x7ff6388d14d5 <main+46>:    movzx  eax,WORD PTR [r10+0x4]
(gdb) x/2xb 0x7ff6388d70b4
0x7ff6388d70b4 <Bytes+132>:    0x64    0x86
(gdb) stepi
(gdb) info registers
* rax 0x8664             34404                  r8  0x5a               90                   * rip    0x7ff6388d14da     <main+51>
  rbx 0x7ff6388d7030     140695487475760        r9  0x50               80                     eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ff6388d70b0     140695487475888        cs     0x33               51
  rdx 0x4d               77                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000045    0x00007ff6388d8150
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/2xb 0x7ff6388d70b4
0x7ff6388d70b4 <Bytes+132>:    0x64    0x86
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff6388d70b0`. It calculates `r10+0x4` and gets `0x7ff6388d70b4`. It takes the small number `0x8664` (with a sign that is -31132) from the memory at `[r10+4]` (2 bytes) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 34404 (in hex `0x8664`).
- **Registers:**  `rax` was `0x45` and is now `0x8664`. `rip` was `0x7ff6388d14d5` and is now `0x7ff6388d14da`. The instruction is 5 bytes long (`41 0f b7 42 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6388d70b4`: `64 86`. The lowest byte stands first. Reading does not change them. As a number that is `0x8664` (with a sign that is -31132).

#### Step 33 of 39, line 104: `mov [rsp+40], rax`

*place 6*

```text
(gdb) x/i $rip
=> 0x7ff6388d14da <main+51>:    mov    QWORD PTR [rsp+0x28],rax
(gdb) x/8xb 0x5ffe78
0x5ffe78:    0x50    0x81    0x8d    0x38    0xf6    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x8664             34404                  r8  0x5a               90                   * rip    0x7ff6388d14df     <main+56>
  rbx 0x7ff6388d7030     140695487475760        r9  0x50               80                     eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ff6388d70b0     140695487475888        cs     0x33               51
  rdx 0x4d               77                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000045    0x0000000000008664
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/8xb 0x5ffe78
0x5ffe78:    0x64    0x86    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291024 (in hex `0x5ffe50`). It calculates `rsp+0x28` and gets `0x5ffe78`. It copies 8 bytes from `rax` into the memory at `[rsp+40]`. The number is 34404 (in hex `0x8664`). Before, the memory at `[rsp+40]` held `0x7ff6388d8150`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6388d14da` and is now `0x7ff6388d14df`. The instruction is 5 bytes long (`48 89 44 24 28`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe78` were `50 81 8d 38 f6 7f 00 00` and are now `64 86 00 00 00 00 00 00`. The lowest byte stands first. As a number that is 34404 (in hex `0x8664`).

#### Step 34 of 39, line 105: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6388d14df <main+56>:    lea    rcx,[rip+0x1b1d]        # 0x7ff6388d3003 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x8664             34404                  r8  0x5a               90                   * rip    0x7ff6388d14e6     <main+63>
  rbx 0x7ff6388d7030     140695487475760        r9  0x50               80                     eflags 0x202              [ IF ]
* rcx 0x7ff6388d3003     140695487459331        r10 0x7ff6388d70b0     140695487475888        cs     0x33               51
  rdx 0x4d               77                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000000045    0x0000000000008664
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6388d3003` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdd0` and is now `0x7ff6388d3003`. `rip` was `0x7ff6388d14df` and is now `0x7ff6388d14e6`. The instruction is 7 bytes long (`48 8d 0d 1d 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 39, line 106: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6388d14e6 <main+63>:    call   0x7ff6388d2640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x15               21                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d14eb     <main.main_Pop_Regi…
  rbx 0x7ff6388d7030     140695487475760      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x000000000000004d
0x5ffe60:    0x000000000000005a    0x0000000000000050
0x5ffe70:    0x0000000000000045    0x0000000000008664
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 21 (in hex `0x15`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x8664` and is now `0x15`. `rcx` was `0x7ff6388d3003` and is now `0x5ffda0`. `rdx` was `0x4d` and is now `0x10000`. `r8` was `0x5a` and is now `0x7ffffffffffffffc`. `r9` was `0x50` and is now `0x2042`. `r10` was `0x7ff6388d70b0` and is now `0x5ffa6c`. `r11` was `0x246` and is now `0x5ffca0`. `rip` was `0x7ff6388d14e6` and is now `0x7ff6388d14eb`. The instruction is 5 bytes long (`e8 55 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 39, line 108: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6388d14eb <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d14ed     <main.main_Pop_Regi…
  rbx 0x7ff6388d7030     140695487475760        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6388d8150    0x000000000000004d
0x5ffe60:    0x000000000000005a    0x0000000000000050
0x5ffe70:    0x0000000000000045    0x0000000000008664
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 21 (in hex `0x15`).
- **Registers:**  `rax` was `0x15` and is now `0x0`. `rip` was `0x7ff6388d14eb` and is now `0x7ff6388d14ed`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 39, line 109: `add rsp, 48`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6388d14ed <main.main_Pop_Registers+2>:    add    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d14f1     <main.main_Pop_Regi…
  rbx 0x7ff6388d7030     140695487475760        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6388d8150    0x00007ff6388d10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6388d1500
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 48 = 6291072 and puts the result into `rsp`. It gives 48 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe80`. `rip` was `0x7ff6388d14ed` and is now `0x7ff6388d14f1`. The instruction is 4 bytes long (`48 83 c4 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 38 of 39, line 110: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6388d14f1 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d14f2     <main.main_Pop_Regi…
* rbx 0x7ff6388d8150     140695487480144        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6388d10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6388d1500    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6388d8150`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x7ff6388d7030` and is now `0x7ff6388d8150`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6388d14f1` and is now `0x7ff6388d14f2`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `50 81 8d 38 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 39 of 39, line 111: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6388d14f2 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6388d10c9     <__tmainCRTStartup+…
  rbx 0x7ff6388d8150     140695487480144        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x7fdf60           8380256                es     0x2b               43
  rbp 0x7ff6388d8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7fdee0           8380128                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6388d1500
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/29xb 0x7ff6388d3000
0x7ff6388d3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x63    0x25    0x63    0x2c
0x7ff6388d3008 <Text+5>:    0x20    0x25    0x63    0x25    0x63    0x2c    0x20    0x6d
0x7ff6388d3010 <Text+13>:    0x61    0x63    0x68    0x69    0x6e    0x65    0x20    0x25
0x7ff6388d3018 <Text+21>:    0x30    0x34    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6388d10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6388d14f2` and is now `0x7ff6388d10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 8d 38 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `myself.asm`: the source code

```nasm
;
; FILE: myself.asm
;
; DESCRIPTION:
; Shows the machine code of one of its functions.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%02X ", 0                                          ; one byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies a number by 3.
;
; @details It is never called. We only read it.
;
; @param   ecx  the number
; @retval  eax  three times the number
;
Triple:
.Triple_Calculate:
  lea       eax, [rcx+rcx*2]                                    ; one time and two times
  ret                                                           ; return to caller
Triple_End:

;
; @brief   Reads code as if it were data.
;
; @details Reading is allowed in .text, writing is not.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with byte 0
.main_Next:
  lea       rax, [Triple]                                       ; load address of the function
  lea       rcx, [Form]                                         ; load address of the line
  movzx     edx, byte [rax+rbx]                                 ; load one byte of code
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next byte
  cmp       ebx, Triple_End-Triple                              ; compare with its size
  jl        .main_Next                                          ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                     | **What it does**                                             |
| -------- | ---------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`              | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern putchar`             | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 23       | `section .data`              | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 24       | `Form:`                      | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 25       | `db "%02X ", 0`              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `section .text`              | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 41       | `Triple:`                    | The function `Triple` begins here. What it does: Multiplies a number by 3. |
| 42       | `.Triple_Calculate:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Triple_Calculate`. |
| 43       | `lea eax, [rcx+rcx*2]`       | It works out the address in `rcx` plus `rcx` times 2 and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 44       | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 45       | `Triple_End:`                | The function `Triple_End` begins here.                       |
| 55       | `main:`                      | The function `main` begins here. What it does: Reads code as if it were data. |
| 56       | `.main_Push_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `push rbx`                   | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `sub rsp, 32`                | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 59       | `xor ebx, ebx`               | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 60       | `.main_Next:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 61       | `lea rax, [Triple]`          | It works out the address of `Triple` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `lea rcx, [Form]`            | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `movzx edx, byte [rax+rbx]`  | It copies the number in memory at the address in `rax` plus `rbx` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 64       | `call printf`                | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 65       | `inc ebx`                    | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 66       | `cmp ebx, Triple_End-Triple` | It compares the number in `ebx` (4 bytes) with the number `Triple_End-Triple`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 67       | `jl .main_Next`              | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 68       | `mov ecx, 10`                | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 69       | `call putchar`               | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 70       | `.main_Pop_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 71       | `xor eax, eax`               | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 72       | `add rsp, 32`                | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 73       | `pop rbx`                    | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 74       | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `myself` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK065
PS> nasm -f win64 myself.asm
PS> gcc myself.obj -o myself.exe
PS> gdb -q .\myself.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7d4201454 in main ()
(gdb) x/i $rip
=> 0x7ff7d4201454 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 65 myself
```

#### Step 1 of 37, line 57: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d4201454 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4207170     140702392545648        r8  0x77bb60           7846752              * rip    0x7ff7d4201455     <main+1>
  rbx 0x7ff7d4207040     140702392545344        r9  0x77b9c8           7846344                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb446a9e2cde1     198215590923745        cs     0x33               51
  rdx 0x778770           7833456                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d4201490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7d4207040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7d4201454` and is now `0x7ff7d4201455`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 20 d4 f7 7f 00 00`. As a number that is `0x7ff7d4207040`.

#### Step 2 of 37, line 58: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d4201455 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4207170     140702392545648        r8  0x77bb60           7846752              * rip    0x7ff7d4201459     <main+5>
  rbx 0x7ff7d4207040     140702392545344        r9  0x77b9c8           7846344                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb446a9e2cde1     198215590923745        cs     0x33               51
  rdx 0x778770           7833456                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d4207040
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff7d4201455` and is now `0x7ff7d4201459`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 37, line 59: `xor ebx, ebx`

*begin with byte 0*

```text
(gdb) x/i $rip
=> 0x7ff7d4201459 <main+5>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4207170     140702392545648        r8  0x77bb60           7846752              * rip    0x7ff7d420145b     <main.main_Next>
* rbx 0x0                0                      r9  0x77b9c8           7846344              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xb446a9e2cde1     198215590923745        cs     0x33               51
  rdx 0x778770           7833456                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d4207040
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0xd4207040` (with a sign that is -736071616).
- **Registers:**  `rbx` was `0x7ff7d4207040` and is now `0x0`. `rip` was `0x7ff7d4201459` and is now `0x7ff7d420145b`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 37, line 61: `lea rax, [Triple]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x7ff7d420145b <main.main_Next>:    lea    rax,[rip+0xffffffffffffffee]        # 0x7ff7d4201450 <Triple.Triple_Calculate>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d4201450     140702392521808        r8  0x77bb60           7846752              * rip    0x7ff7d4201462     <main.main_Next+7>
  rbx 0x0                0                      r9  0x77b9c8           7846344                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xb446a9e2cde1     198215590923745        cs     0x33               51
  rdx 0x778770           7833456                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d4207040
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d4201450` goes into `rax`.
- **Registers:**  `rax` was `0x7ff7d4207170` and is now `0x7ff7d4201450`. `rip` was `0x7ff7d420145b` and is now `0x7ff7d4201462`. The instruction is 7 bytes long (`48 8d 05 ee ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 37, line 62: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d4201462 <main.main_Next+7>:    lea    rcx,[rip+0x1b97]        # 0x7ff7d4203000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4201450     140702392521808        r8  0x77bb60           7846752              * rip    0x7ff7d4201469     <main.main_Next+14>
  rbx 0x0                0                      r9  0x77b9c8           7846344                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7d4203000     140702392528896        r10 0xb446a9e2cde1     198215590923745        cs     0x33               51
  rdx 0x778770           7833456                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d4207040
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d4203000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7d4203000`. `rip` was `0x7ff7d4201462` and is now `0x7ff7d4201469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 37, line 63: `movzx edx, byte [rax+rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff7d4201469 <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff7d4201450
0x7ff7d4201450 <Triple.Triple_Calculate>:    0x8d
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4201450     140702392521808        r8  0x77bb60           7846752              * rip    0x7ff7d420146d     <main.main_Next+18>
  rbx 0x0                0                      r9  0x77b9c8           7846344                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7d4203000     140702392528896        r10 0xb446a9e2cde1     198215590923745        cs     0x33               51
* rdx 0x8d               141                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7d4207040
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d4201450
0x7ff7d4201450 <Triple.Triple_Calculate>:    0x8d
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d4201450` and `rbx` holds `0`. It calculates `rax+rbx` and gets `0x7ff7d4201450`. It takes the small number `0x8d` (with a sign that is -115) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 141 (in hex `0x8d`).
- **Registers:**  `rdx` was `0x778770` and is now `0x8d`. `rip` was `0x7ff7d4201469` and is now `0x7ff7d420146d`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d4201450`: `8d`. The lowest byte stands first. Reading does not change them.

#### Step 7 of 37, line 64: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d420146d <main.main_Next+18>:    call   0x7ff7d42025e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201472     <main.main_Next+23>
  rbx 0x0                0                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000008d
0x5ffe70:    0x000000000077bb60    0x000000000077b9c8
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7d4201450` and is now `0x3`. `rcx` was `0x7ff7d4203000` and is now `0x5ffdb0`. `rdx` was `0x8d` and is now `0x10000`. `r8` was `0x77bb60` and is now `0x7ffffffffffffffc`. `r9` was `0x77b9c8` and is now `0x2042`. `r10` was `0xb446a9e2cde1` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7d420146d` and is now `0x7ff7d4201472`. The instruction is 5 bytes long (`e8 6e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 37, line 65: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff7d4201472 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201474     <main.main_Next+25>
* rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000008d
0x5ffe70:    0x000000000077bb60    0x000000000077b9c8
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff7d4201472` and is now `0x7ff7d4201474`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 37, line 66: `cmp ebx, Triple_End-Triple`

*compare with its size*

```text
(gdb) x/i $rip
=> 0x7ff7d4201474 <main.main_Next+25>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201477     <main.main_Next+28>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000008d
0x5ffe70:    0x000000000077bb60    0x000000000077b9c8
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `4`. Secretly it subtracts: 1 − 4 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d4201474` and is now `0x7ff7d4201477`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 37, line 67: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7d4201477 <main.main_Next+28>:    jl     0x7ff7d420145b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d420145b     <main.main_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000008d
0x5ffe70:    0x000000000077bb60    0x000000000077b9c8
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7d4201477` and is now `0x7ff7d420145b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 37, line 61: `lea rax, [Triple]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x7ff7d420145b <main.main_Next>:    lea    rax,[rip+0xffffffffffffffee]        # 0x7ff7d4201450 <Triple.Triple_Calculate>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d4201450     140702392521808        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201462     <main.main_Next+7>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000008d
0x5ffe70:    0x000000000077bb60    0x000000000077b9c8
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d4201450` goes into `rax`.
- **Registers:**  `rax` was `0x3` and is now `0x7ff7d4201450`. `rip` was `0x7ff7d420145b` and is now `0x7ff7d4201462`. The instruction is 7 bytes long (`48 8d 05 ee ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 37, line 62: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d4201462 <main.main_Next+7>:    lea    rcx,[rip+0x1b97]        # 0x7ff7d4203000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4201450     140702392521808        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201469     <main.main_Next+14>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff7d4203000     140702392528896        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000008d
0x5ffe70:    0x000000000077bb60    0x000000000077b9c8
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d4203000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d4203000`. `rip` was `0x7ff7d4201462` and is now `0x7ff7d4201469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 37, line 63: `movzx edx, byte [rax+rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff7d4201469 <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff7d4201451
0x7ff7d4201451 <Triple.Triple_Calculate+1>:    0x04
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4201450     140702392521808        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d420146d     <main.main_Next+18>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7d4203000     140702392528896        r10 0x1                1                      cs     0x33               51
* rdx 0x4                4                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000008d
0x5ffe70:    0x000000000077bb60    0x000000000077b9c8
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d4201451
0x7ff7d4201451 <Triple.Triple_Calculate+1>:    0x04
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d4201450` and `rbx` holds `1`. It calculates `rax+rbx` and gets `0x7ff7d4201451`. It takes the small number `4` from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `4`.
- **Registers:**  `rdx` was `0x10000` and is now `0x4`. `rip` was `0x7ff7d4201469` and is now `0x7ff7d420146d`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d4201451`: `04`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 37, line 64: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d420146d <main.main_Next+18>:    call   0x7ff7d42025e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201472     <main.main_Next+23>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7d4201450` and is now `0x3`. `rcx` was `0x7ff7d4203000` and is now `0x5ffdb0`. `rdx` was `0x4` and is now `0x10000`. `r10` was `0x1` and is now `0x5ffa7f`. `rip` was `0x7ff7d420146d` and is now `0x7ff7d4201472`. The instruction is 5 bytes long (`e8 6e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 37, line 65: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff7d4201472 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201474     <main.main_Next+25>
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff7d4201472` and is now `0x7ff7d4201474`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 37, line 66: `cmp ebx, Triple_End-Triple`

*compare with its size*

```text
(gdb) x/i $rip
=> 0x7ff7d4201474 <main.main_Next+25>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201477     <main.main_Next+28>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `4`. Secretly it subtracts: 2 − 4 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d4201474` and is now `0x7ff7d4201477`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 37, line 67: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7d4201477 <main.main_Next+28>:    jl     0x7ff7d420145b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d420145b     <main.main_Next>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7d4201477` and is now `0x7ff7d420145b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 37, line 61: `lea rax, [Triple]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x7ff7d420145b <main.main_Next>:    lea    rax,[rip+0xffffffffffffffee]        # 0x7ff7d4201450 <Triple.Triple_Calculate>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d4201450     140702392521808        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201462     <main.main_Next+7>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d4201450` goes into `rax`.
- **Registers:**  `rax` was `0x3` and is now `0x7ff7d4201450`. `rip` was `0x7ff7d420145b` and is now `0x7ff7d4201462`. The instruction is 7 bytes long (`48 8d 05 ee ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 37, line 62: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d4201462 <main.main_Next+7>:    lea    rcx,[rip+0x1b97]        # 0x7ff7d4203000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4201450     140702392521808        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201469     <main.main_Next+14>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff7d4203000     140702392528896        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d4203000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d4203000`. `rip` was `0x7ff7d4201462` and is now `0x7ff7d4201469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 37, line 63: `movzx edx, byte [rax+rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff7d4201469 <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff7d4201452
0x7ff7d4201452 <Triple.Triple_Calculate+2>:    0x49
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4201450     140702392521808        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d420146d     <main.main_Next+18>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7d4203000     140702392528896        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x49               73                     r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000004
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d4201452
0x7ff7d4201452 <Triple.Triple_Calculate+2>:    0x49
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d4201450` and `rbx` holds `2`. It calculates `rax+rbx` and gets `0x7ff7d4201452`. It takes the small number 73 (in hex `0x49`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 73 (in hex `0x49`).
- **Registers:**  `rdx` was `0x10000` and is now `0x49`. `rip` was `0x7ff7d4201469` and is now `0x7ff7d420146d`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d4201452`: `49`. The lowest byte stands first. Reading does not change them.

#### Step 21 of 37, line 64: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d420146d <main.main_Next+18>:    call   0x7ff7d42025e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201472     <main.main_Next+23>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000049
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7d4201450` and is now `0x3`. `rcx` was `0x7ff7d4203000` and is now `0x5ffdb0`. `rdx` was `0x49` and is now `0x10000`. `r10` was `0x5ffa7f` and is now `0x5ffa7e`. `rip` was `0x7ff7d420146d` and is now `0x7ff7d4201472`. The instruction is 5 bytes long (`e8 6e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 37, line 65: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff7d4201472 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201474     <main.main_Next+25>
* rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000049
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x7ff7d4201472` and is now `0x7ff7d4201474`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 37, line 66: `cmp ebx, Triple_End-Triple`

*compare with its size*

```text
(gdb) x/i $rip
=> 0x7ff7d4201474 <main.main_Next+25>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201477     <main.main_Next+28>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000049
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `4`. Secretly it subtracts: 3 − 4 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d4201474` and is now `0x7ff7d4201477`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 37, line 67: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7d4201477 <main.main_Next+28>:    jl     0x7ff7d420145b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d420145b     <main.main_Next>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000049
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7d4201477` and is now `0x7ff7d420145b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 37, line 61: `lea rax, [Triple]`

*load address of the function*

```text
(gdb) x/i $rip
=> 0x7ff7d420145b <main.main_Next>:    lea    rax,[rip+0xffffffffffffffee]        # 0x7ff7d4201450 <Triple.Triple_Calculate>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7d4201450     140702392521808        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201462     <main.main_Next+7>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000049
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d4201450` goes into `rax`.
- **Registers:**  `rax` was `0x3` and is now `0x7ff7d4201450`. `rip` was `0x7ff7d420145b` and is now `0x7ff7d4201462`. The instruction is 7 bytes long (`48 8d 05 ee ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 37, line 62: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7d4201462 <main.main_Next+7>:    lea    rcx,[rip+0x1b97]        # 0x7ff7d4203000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4201450     140702392521808        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201469     <main.main_Next+14>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff7d4203000     140702392528896        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000049
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7d4203000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7d4203000`. `rip` was `0x7ff7d4201462` and is now `0x7ff7d4201469`. The instruction is 7 bytes long (`48 8d 0d 97 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 37, line 63: `movzx edx, byte [rax+rbx]`

*load one byte of code*

```text
(gdb) x/i $rip
=> 0x7ff7d4201469 <main.main_Next+14>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff7d4201453
0x7ff7d4201453 <Triple.Triple_Calculate+3>:    0xc3
(gdb) stepi
(gdb) info registers
  rax 0x7ff7d4201450     140702392521808        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d420146d     <main.main_Next+18>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7d4203000     140702392528896        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0xc3               195                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000049
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/1xb 0x7ff7d4201453
0x7ff7d4201453 <Triple.Triple_Calculate+3>:    0xc3
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff7d4201450` and `rbx` holds `3`. It calculates `rax+rbx` and gets `0x7ff7d4201453`. It takes the small number `0xc3` (with a sign that is -61) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 195 (in hex `0xc3`).
- **Registers:**  `rdx` was `0x10000` and is now `0xc3`. `rip` was `0x7ff7d4201469` and is now `0x7ff7d420146d`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7d4201453`: `c3`. The lowest byte stands first. Reading does not change them.

#### Step 28 of 37, line 64: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7d420146d <main.main_Next+18>:    call   0x7ff7d42025e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201472     <main.main_Next+23>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000c3
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7d4201450` and is now `0x3`. `rcx` was `0x7ff7d4203000` and is now `0x5ffdb0`. `rdx` was `0xc3` and is now `0x10000`. `rip` was `0x7ff7d420146d` and is now `0x7ff7d4201472`. The instruction is 5 bytes long (`e8 6e 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 37, line 65: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff7d4201472 <main.main_Next+23>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201474     <main.main_Next+25>
* rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000c3
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x7ff7d4201472` and is now `0x7ff7d4201474`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 37, line 66: `cmp ebx, Triple_End-Triple`

*compare with its size*

```text
(gdb) x/i $rip
=> 0x7ff7d4201474 <main.main_Next+25>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201477     <main.main_Next+28>
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000c3
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `4`. Secretly it subtracts: 4 − 4 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7d4201474` and is now `0x7ff7d4201477`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 37, line 67: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7d4201477 <main.main_Next+28>:    jl     0x7ff7d420145b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201479     <main.main_Next+30>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000c3
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7d4201477` and is now `0x7ff7d4201479`. The instruction is 2 bytes long (`7c e2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 37, line 68: `mov ecx, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7d4201479 <main.main_Next+30>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d420147e     <main.main_Next+35>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0xa                10                     r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000c3
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0xa`. `rip` was `0x7ff7d4201479` and is now `0x7ff7d420147e`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 37, line 69: `call putchar`

*end the line*

```text
(gdb) x/i $rip
=> 0x7ff7d420147e <main.main_Next+35>:    call   0x7ff7d4202770 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201483     <main.main_Pop_Regi…
  rbx 0x4                4                    * r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000c3
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0xa`. `rcx` was `0xa` and is now `0x5ffe10`. `r9` was `0x2042` and is now `0x1`. `r10` was `0x5ffa7e` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff7d420147e` and is now `0x7ff7d4201483`. The instruction is 5 bytes long (`e8 ed 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 37, line 71: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7d4201483 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201485     <main.main_Pop_Regi…
  rbx 0x4                4                      r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000000000c3
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x7ff7d4201483` and is now `0x7ff7d4201485`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 37, line 72: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d4201485 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d4201489     <main.main_Pop_Regi…
  rbx 0x4                4                      r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7d4207040    0x00007ff7d42010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d4201490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff7d4201485` and is now `0x7ff7d4201489`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 36 of 37, line 73: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7d4201489 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d420148a     <main.main_Pop_Regi…
* rbx 0x7ff7d4207040     140702392545344        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7d42010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7d4201490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7d4207040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x4` and is now `0x7ff7d4207040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7d4201489` and is now `0x7ff7d420148a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 20 d4 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 37 of 37, line 74: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7d420148a <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7d42010c9     <__tmainCRTStartup+…
  rbx 0x7ff7d4207040     140702392545344        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x778770           7833456                es     0x2b               43
  rbp 0x7ff7d4207048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x778700           7833344                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7d4201490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/6xb 0x7ff7d4203000
0x7ff7d4203000 <__data_start__>:    0x25    0x30    0x32    0x58    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7d42010c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7d420148a` and is now `0x7ff7d42010c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 20 d4 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**2 lines did not run.** Nothing in our recording leads there. You find the words for each line above:

`43` `lea eax, [rcx+rcx*2]`<br>`44` `ret`

---

## `sections.asm`: the source code

```nasm
;
; FILE: sections.asm
;
; DESCRIPTION:
; Lists the sections of its own file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern GetModuleFileNameA                                       ; gives the name of our own file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MOST                          equ 4096                          ; how much of the file we read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Mode_Read:
  db        "rb", 0                                             ; read bytes
Text:
  db        "%-8.8s %6d bytes", 10, 0                           ; line for one section

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bytes:
  resb      MOST                                                ; the beginning of the file
Path:
  resb      260                                                 ; name of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the beginning of its own file.
;
; @details The system knows where the file lies.
;
; @param   None
; @retval  eax  how many bytes were read
;
Load_Myself:
.Load_Myself_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ecx, ecx                                            ; place 1: 0 means this program
  lea       rdx, [Path]                                         ; place 2: room for the name
  mov       r8d, 260                                            ; place 3: size of the room
  call      GetModuleFileNameA                                  ; ask Windows
  lea       rcx, [Path]                                         ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Bytes]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, MOST                                           ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read the beginning
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.Load_Myself_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Walks through the list of sections or segments.
;
; @details Every entry is a struct with a fixed size.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  mov       eax, [rbx+0x3C]                                     ; place of the header
  add       rbx, rax                                            ; go to the header
  movzx     r12d, word [rbx+6]                                  ; load the number of sections
  movzx     eax, word [rbx+20]                                  ; size of the second header
  lea       rbx, [rbx+rax+24]                                   ; the list begins behind it
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       rdx, rbx                                            ; the name is the first field
  mov       r8d, [rbx+16]                                       ; load the size in the file
  call      printf                                              ; show it
  add       rbx, 40                                             ; every entry has 40 bytes
  dec       r12d                                                ; one entry less
  jnz       .main_Next                                          ; repeat for all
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
| 14       | `extern fclose`                | `fclose` is not in this file. The linker finds it in a library. |
| 15       | `extern fopen`                 | `fopen` is not in this file. The linker finds it in a library. |
| 16       | `extern fread`                 | `fread` is not in this file. The linker finds it in a library. |
| 17       | `extern GetModuleFileNameA`    | `GetModuleFileNameA` is not in this file. The linker finds it in a library. |
| 18       | `extern printf`                | `printf` is not in this file. The linker finds it in a library. |
| 20       | `global main`                  | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `MOST equ 4096`                | It gives a number a name: `MOST` means `4096` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `section .data`                | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `Mode_Read:`                   | A name for the memory that follows. In the code, `Mode_Read` is the address of its first byte, and `[Mode_Read]` is what lies there. |
| 30       | `db "rb", 0`                   | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Text:`                        | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 32       | `db "%-8.8s %6d bytes", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `section .bss`                 | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 39       | `Bytes:`                       | A name for the memory that follows. In the code, `Bytes` is the address of its first byte, and `[Bytes]` is what lies there. |
| 40       | `resb MOST`                    | It reserves room in memory: `MOST` times 1 byte. It is 0 when the program starts. |
| 41       | `Path:`                        | A name for the memory that follows. In the code, `Path` is the address of its first byte, and `[Path]` is what lies there. |
| 42       | `resb 260`                     | It reserves room in memory: `260` times 1 byte. It is 0 when the program starts. |
| 48       | `section .text`                | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 58       | `Load_Myself:`                 | The function `Load_Myself` begins here. What it does: Reads the beginning of its own file. |
| 59       | `.Load_Myself_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Load_Myself_Push_Registers`. |
| 60       | `push rbx`                     | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 61       | `sub rsp, 32`                  | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 62       | `xor ecx, ecx`                 | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 63       | `lea rdx, [Path]`              | It works out the address of `Path` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `mov r8d, 260`                 | It puts the number 260 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 65       | `call GetModuleFileNameA`      | It calls the function `GetModuleFileNameA`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `GetModuleFileNameA`. When `GetModuleFileNameA` is done, its `ret` comes back to the next line. What `GetModuleFileNameA` does: gives the name of our own file. |
| 66       | `lea rcx, [Path]`              | It works out the address of `Path` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `lea rdx, [Mode_Read]`         | It works out the address of `Mode_Read` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `call fopen`                   | It calls the function `fopen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fopen`. When `fopen` is done, its `ret` comes back to the next line. What `fopen` does: opens a file. |
| 69       | `mov rbx, rax`                 | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 70       | `lea rcx, [Bytes]`             | It works out the address of `Bytes` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `mov edx, 1`                   | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 72       | `mov r8d, MOST`                | It puts the number `MOST` (that is 4096) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 73       | `mov r9, rbx`                  | It copies the number in `rbx` into `r9`. `rbx` keeps its number, the old number in `r9` is gone. No flag changes. |
| 74       | `call fread`                   | It calls the function `fread`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fread`. When `fread` is done, its `ret` comes back to the next line. What `fread` does: reads bytes from a file. |
| 75       | `mov rcx, rbx`                 | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 76       | `call fclose`                  | It calls the function `fclose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `fclose`. When `fclose` is done, its `ret` comes back to the next line. What `fclose` does: closes a file. |
| 77       | `.Load_Myself_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Load_Myself_Pop_Registers`. |
| 78       | `add rsp, 32`                  | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 79       | `pop rbx`                      | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 80       | `ret`                          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 90       | `main:`                        | The function `main` begins here. What it does: Walks through the list of sections or segments. |
| 91       | `.main_Push_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 92       | `push rbx`                     | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 93       | `push r12`                     | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 94       | `sub rsp, 40`                  | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 95       | `call Load_Myself`             | It calls the function `Load_Myself`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Myself`. When `Load_Myself` is done, its `ret` comes back to the next line. What `Load_Myself` does: Reads the beginning of its own file. |
| 96       | `lea rbx, [Bytes]`             | It works out the address of `Bytes` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 97       | `mov eax, [rbx+0x3C]`          | It goes to the memory at the address in `rbx` plus 0x3C, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 98       | `add rbx, rax`                 | It adds the number in `rax` to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 99       | `movzx r12d, word [rbx+6]`     | It copies the number in memory at the address in `rbx` plus 6 (2 bytes) into the larger register `r12d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 100      | `movzx eax, word [rbx+20]`     | It copies the number in memory at the address in `rbx` plus 20 (2 bytes) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 101      | `lea rbx, [rbx+rax+24]`        | It works out the address in `rbx` plus `rax` plus 24 and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 102      | `.main_Next:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 103      | `lea rcx, [Text]`              | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 104      | `mov rdx, rbx`                 | It copies the number in `rbx` into `rdx`. `rbx` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 105      | `mov r8d, [rbx+16]`            | It goes to the memory at the address in `rbx` plus 16, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 106      | `call printf`                  | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 107      | `add rbx, 40`                  | It adds the number 40 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 108      | `dec r12d`                     | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 109      | `jnz .main_Next`               | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 110      | `.main_Pop_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 111      | `xor eax, eax`                 | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 112      | `add rsp, 40`                  | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 113      | `pop r12`                      | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 114      | `pop rbx`                      | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 115      | `ret`                          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `sections` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK065
PS> nasm -f win64 sections.asm
PS> gcc sections.obj -o sections.exe
PS> gdb -q .\sections.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7845c14a7 in main ()
(gdb) x/i $rip
=> 0x7ff7845c14a7 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 65 sections
```

#### Step 1 of 168, line 92: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7845c14a7 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7845c8290     140701054304912        r8  0x777290           7828112              * rip    0x7ff7845c14a8     <main+1>
  rbx 0x7ff7845c8150     140701054304592        r9  0x7738b8           7813304                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd206d5908069     230926794653801        cs     0x33               51
  rdx 0x76df80           7790464                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7845c1500
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7845c8150` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7845c14a7` and is now `0x7ff7845c14a8`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `50 81 5c 84 f7 7f 00 00`. As a number that is `0x7ff7845c8150`.

#### Step 2 of 168, line 93: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7845c14a8 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7845c8290     140701054304912        r8  0x777290           7828112              * rip    0x7ff7845c14aa     <main+3>
  rbx 0x7ff7845c8150     140701054304592        r9  0x7738b8           7813304                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd206d5908069     230926794653801        cs     0x33               51
  rdx 0x76df80           7790464                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7845c8150
0x5ffe88:    0x00007ff7845c10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7845c1500    0x00000000005ffedc
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7845c14a8` and is now `0x7ff7845c14aa`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 168, line 94: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7845c14aa <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7845c8290     140701054304912        r8  0x777290           7828112              * rip    0x7ff7845c14ae     <main+7>
  rbx 0x7ff7845c8150     140701054304592        r9  0x7738b8           7813304                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd206d5908069     230926794653801        cs     0x33               51
  rdx 0x76df80           7790464                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff7845c14aa` and is now `0x7ff7845c14ae`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 168, line 95: `call Load_Myself`

*read the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c14ae <main+7>:    call   0x7ff7845c1450 <Load_Myself.Load_Myself_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7845c8290     140701054304912        r8  0x777290           7828112              * rip    0x7ff7845c1450     <Load_Myself.Load_M…
  rbx 0x7ff7845c8150     140701054304592        r9  0x7738b8           7813304                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd206d5908069     230926794653801        cs     0x33               51
  rdx 0x76df80           7790464                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7845c14b3    0x00007ff7845c8150
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7845c8150
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7845c14b3`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Load_Myself`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7845c14ae` and is now `0x7ff7845c1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `b3 14 5c 84 f7 7f 00 00`. As a number that is `0x7ff7845c14b3`.

#### Step 5 of 168, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7845c1450 <Load_Myself.Load_Myself_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7845c8290     140701054304912        r8  0x777290           7828112              * rip    0x7ff7845c1451     <Load_Myself.Load_M…
  rbx 0x7ff7845c8150     140701054304592        r9  0x7738b8           7813304                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xd206d5908069     230926794653801        cs     0x33               51
  rdx 0x76df80           7790464                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number `0x7ff7845c8150` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff7845c1450` and is now `0x7ff7845c1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `50 81 5c 84 f7 7f 00 00`. As a number that is `0x7ff7845c8150`.

#### Step 6 of 168, line 61: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7845c1451 <Load_Myself.Load_Myself_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7845c8290     140701054304912        r8  0x777290           7828112              * rip    0x7ff7845c1455     <Load_Myself.Load_M…
  rbx 0x7ff7845c8150     140701054304592        r9  0x7738b8           7813304              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xd206d5908069     230926794653801        cs     0x33               51
  rdx 0x76df80           7790464                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff7845c1451` and is now `0x7ff7845c1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 7 of 168, line 62: `xor ecx, ecx`

*place 1: 0 means this program*

```text
(gdb) x/i $rip
=> 0x7ff7845c1455 <Load_Myself.Load_Myself_Push_Registers+5>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7845c8290     140701054304912        r8  0x777290           7828112              * rip    0x7ff7845c1457     <Load_Myself.Load_M…
  rbx 0x7ff7845c8150     140701054304592        r9  0x7738b8           7813304              * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0xd206d5908069     230926794653801        cs     0x33               51
  rdx 0x76df80           7790464                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held `1`.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff7845c1455` and is now `0x7ff7845c1457`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 168, line 63: `lea rdx, [Path]`

*place 2: room for the name*

```text
(gdb) x/i $rip
=> 0x7ff7845c1457 <Load_Myself.Load_Myself_Push_Registers+7>:    lea    rdx,[rip+0x6bd2]        # 0x7ff7845c8030 <Path>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7845c8290     140701054304912        r8  0x777290           7828112              * rip    0x7ff7845c145e     <Load_Myself.Load_M…
  rbx 0x7ff7845c8150     140701054304592        r9  0x7738b8           7813304                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xd206d5908069     230926794653801        cs     0x33               51
* rdx 0x7ff7845c8030     140701054304304        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c8030` goes into `rdx`.
- **Registers:**  `rdx` was `0x76df80` and is now `0x7ff7845c8030`. `rip` was `0x7ff7845c1457` and is now `0x7ff7845c145e`. The instruction is 7 bytes long (`48 8d 15 d2 6b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 168, line 64: `mov r8d, 260`

*place 3: size of the room*

```text
(gdb) x/i $rip
=> 0x7ff7845c145e <Load_Myself.Load_Myself_Push_Registers+14>:    mov    r8d,0x104
(gdb) stepi
(gdb) info registers
  rax 0x7ff7845c8290     140701054304912      * r8  0x104              260                  * rip    0x7ff7845c1464     <Load_Myself.Load_M…
  rbx 0x7ff7845c8150     140701054304592        r9  0x7738b8           7813304                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xd206d5908069     230926794653801        cs     0x33               51
  rdx 0x7ff7845c8030     140701054304304        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It puts the number 260 (in hex `0x104`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x777290`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x777290` and is now `0x104`. `rip` was `0x7ff7845c145e` and is now `0x7ff7845c1464`. The instruction is 6 bytes long (`41 b8 04 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 168, line 65: `call GetModuleFileNameA`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff7845c1464 <Load_Myself.Load_Myself_Push_Registers+20>:    call   0x7ff7845c28f8 <GetModuleFileNameA>
(gdb) nexti
(gdb) info registers
* rax 0x40               64                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c1469     <Load_Myself.Load_M…
  rbx 0x7ff7845c8150     140701054304592      * r9  0x7739e0           7813600              * eflags 0x206              [ PF IF ]
* rcx 0x760000           7733248              * r10 0x760000           7733248                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffe00           6290944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff7845c8150    0x0000000000000001
0x5ffe30:    0x00007ffd00000104    0x0000000000000041
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `GetModuleFileNameA`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 64 (in hex `0x40`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7845c8290` and is now `0x40`. `rcx` was `0x0` and is now `0x760000`. `rdx` was `0x7ff7845c8030` and is now `0x10000`. `r8` was `0x104` and is now `0x7ffffffffffffffc`. `r9` was `0x7738b8` and is now `0x7739e0`. `r10` was `0xd206d5908069` and is now `0x760000`. `r11` was `0x5ffe88` and is now `0x5ffe00`. `rip` was `0x7ff7845c1464` and is now `0x7ff7845c1469`. The instruction is 5 bytes long (`e8 8f 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 168, line 66: `lea rcx, [Path]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff7845c1469 <Load_Myself.Load_Myself_Push_Registers+25>:    lea    rcx,[rip+0x6bc0]        # 0x7ff7845c8030 <Path>
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c1470     <Load_Myself.Load_M…
  rbx 0x7ff7845c8150     140701054304592        r9  0x7739e0           7813600                eflags 0x206              [ PF IF ]
* rcx 0x7ff7845c8030     140701054304304        r10 0x760000           7733248                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffe00           6290944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff7845c8150    0x0000000000000001
0x5ffe30:    0x00007ffd00000104    0x0000000000000041
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c8030` goes into `rcx`.
- **Registers:**  `rcx` was `0x760000` and is now `0x7ff7845c8030`. `rip` was `0x7ff7845c1469` and is now `0x7ff7845c1470`. The instruction is 7 bytes long (`48 8d 0d c0 6b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 168, line 67: `lea rdx, [Mode_Read]`

*load address of the way*

```text
(gdb) x/i $rip
=> 0x7ff7845c1470 <Load_Myself.Load_Myself_Push_Registers+32>:    lea    rdx,[rip+0x1b89]        # 0x7ff7845c3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x40               64                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c1477     <Load_Myself.Load_M…
  rbx 0x7ff7845c8150     140701054304592        r9  0x7739e0           7813600                eflags 0x206              [ PF IF ]
  rcx 0x7ff7845c8030     140701054304304        r10 0x760000           7733248                cs     0x33               51
* rdx 0x7ff7845c3000     140701054283776        r11 0x5ffe00           6290944                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff7845c8150    0x0000000000000001
0x5ffe30:    0x00007ffd00000104    0x0000000000000041
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c3000` goes into `rdx`. This is the address of `Mode_Read`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7845c3000`. `rip` was `0x7ff7845c1470` and is now `0x7ff7845c1477`. The instruction is 7 bytes long (`48 8d 15 89 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 168, line 68: `call fopen`

*open the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c1477 <Load_Myself.Load_Myself_Push_Registers+39>:    call   0x7ff7845c27d8 <fopen>
(gdb) nexti
(gdb) info registers
* rax 0x7739e0           7813600                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c147c     <Load_Myself.Load_M…
  rbx 0x7ff7845c8150     140701054304592      * r9  0x773a70           7813744                eflags 0x206              [ PF IF ]
* rcx 0x1                1                      r10 0x760000           7733248                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcf0           6290672                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000007739e0    0x00007ff7845c8150
0x5ffe30:    0x0000000000000001    0x00000000007739e0
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `fopen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 7813600 (in hex `0x7739e0`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x40` and is now `0x7739e0`. `rcx` was `0x7ff7845c8030` and is now `0x1`. `rdx` was `0x7ff7845c3000` and is now `0x10000`. `r9` was `0x7739e0` and is now `0x773a70`. `r11` was `0x5ffe00` and is now `0x5ffcf0`. `rip` was `0x7ff7845c1477` and is now `0x7ff7845c147c`. The instruction is 5 bytes long (`e8 5c 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 168, line 69: `mov rbx, rax`

*keep the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c147c <Load_Myself.Load_Myself_Push_Registers+44>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7739e0           7813600                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c147f     <Load_Myself.Load_M…
* rbx 0x7739e0           7813600                r9  0x773a70           7813744                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x760000           7733248                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcf0           6290672                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000007739e0    0x00007ff7845c8150
0x5ffe30:    0x0000000000000001    0x00000000007739e0
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 7813600 (in hex `0x7739e0`). Before, `rbx` held `0x7ff7845c8150`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff7845c8150` and is now `0x7739e0`. `rip` was `0x7ff7845c147c` and is now `0x7ff7845c147f`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 168, line 70: `lea rcx, [Bytes]`

*place 1: address in memory*

```text
(gdb) x/i $rip
=> 0x7ff7845c147f <Load_Myself.Load_Myself_Push_Registers+47>:    lea    rcx,[rip+0x5baa]        # 0x7ff7845c7030 <Bytes>
(gdb) stepi
(gdb) info registers
  rax 0x7739e0           7813600                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c1486     <Load_Myself.Load_M…
  rbx 0x7739e0           7813600                r9  0x773a70           7813744                eflags 0x206              [ PF IF ]
* rcx 0x7ff7845c7030     140701054300208        r10 0x760000           7733248                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcf0           6290672                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000007739e0    0x00007ff7845c8150
0x5ffe30:    0x0000000000000001    0x00000000007739e0
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c7030` goes into `rcx`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7845c7030`. `rip` was `0x7ff7845c147f` and is now `0x7ff7845c1486`. The instruction is 7 bytes long (`48 8d 0d aa 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 168, line 71: `mov edx, 1`

*place 2: bytes of one thing*

```text
(gdb) x/i $rip
=> 0x7ff7845c1486 <Load_Myself.Load_Myself_Push_Registers+54>:    mov    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7739e0           7813600                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c148b     <Load_Myself.Load_M…
  rbx 0x7739e0           7813600                r9  0x773a70           7813744                eflags 0x206              [ PF IF ]
  rcx 0x7ff7845c7030     140701054300208        r10 0x760000           7733248                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffcf0           6290672                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000007739e0    0x00007ff7845c8150
0x5ffe30:    0x0000000000000001    0x00000000007739e0
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It puts the number `1` into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7845c1486` and is now `0x7ff7845c148b`. The instruction is 5 bytes long (`ba 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 168, line 72: `mov r8d, MOST`

*place 3: how many things*

```text
(gdb) x/i $rip
=> 0x7ff7845c148b <Load_Myself.Load_Myself_Push_Registers+59>:    mov    r8d,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x7739e0           7813600              * r8  0x1000             4096                 * rip    0x7ff7845c1491     <Load_Myself.Load_M…
  rbx 0x7739e0           7813600                r9  0x773a70           7813744                eflags 0x206              [ PF IF ]
  rcx 0x7ff7845c7030     140701054300208        r10 0x760000           7733248                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffcf0           6290672                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000007739e0    0x00007ff7845c8150
0x5ffe30:    0x0000000000000001    0x00000000007739e0
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1000`. `rip` was `0x7ff7845c148b` and is now `0x7ff7845c1491`. The instruction is 6 bytes long (`41 b8 00 10 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 168, line 73: `mov r9, rbx`

*place 4: the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c1491 <Load_Myself.Load_Myself_Push_Registers+65>:    mov    r9,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7739e0           7813600                r8  0x1000             4096                 * rip    0x7ff7845c1494     <Load_Myself.Load_M…
  rbx 0x7739e0           7813600              * r9  0x7739e0           7813600                eflags 0x206              [ PF IF ]
  rcx 0x7ff7845c7030     140701054300208        r10 0x760000           7733248                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffcf0           6290672                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000007739e0    0x00007ff7845c8150
0x5ffe30:    0x0000000000000001    0x00000000007739e0
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `r9`. The number is 7813600 (in hex `0x7739e0`). Before, `r9` held `0x773a70`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `r9` was `0x773a70` and is now `0x7739e0`. `rip` was `0x7ff7845c1491` and is now `0x7ff7845c1494`. The instruction is 3 bytes long (`49 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 168, line 74: `call fread`

*read the beginning*

```text
(gdb) x/i $rip
=> 0x7ff7845c1494 <Load_Myself.Load_Myself_Push_Registers+68>:    call   0x7ff7845c27e0 <fread>
(gdb) nexti
(gdb) info registers
* rax 0x1000             4096                 * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c1499     <Load_Myself.Load_M…
  rbx 0x7739e0           7813600              * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x0                0                    * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000007739e0    0x00007ff7845c8150
0x5ffe30:    0x0000000000000001    0x00000000007739e0
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `fread`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 4096 (in hex `0x1000`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7739e0` and is now `0x1000`. `rcx` was `0x7ff7845c7030` and is now `0x0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x1000` and is now `0x7ffffffffffffffc`. `r9` was `0x7739e0` and is now `0x0`. `r10` was `0x760000` and is now `0x0`. `r11` was `0x5ffcf0` and is now `0x246`. `rip` was `0x7ff7845c1494` and is now `0x7ff7845c1499`. The instruction is 5 bytes long (`e8 47 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 168, line 75: `mov rcx, rbx`

*load the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c1499 <Load_Myself.Load_Myself_Push_Registers+73>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1000             4096                   r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c149c     <Load_Myself.Load_M…
  rbx 0x7739e0           7813600                r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7739e0           7813600                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000007739e0    0x00007ff7845c8150
0x5ffe30:    0x0000000000000001    0x00000000007739e0
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 7813600 (in hex `0x7739e0`). Before, `rcx` held `0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x0` and is now `0x7739e0`. `rip` was `0x7ff7845c1499` and is now `0x7ff7845c149c`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 168, line 76: `call fclose`

*close it*

```text
(gdb) x/i $rip
=> 0x7ff7845c149c <Load_Myself.Load_Myself_Push_Registers+76>:    call   0x7ff7845c27d0 <fclose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14a1     <Load_Myself.Load_M…
  rbx 0x7739e0           7813600                r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000007739e0    0x00007ff7845c8150
0x5ffe30:    0x0000000000000001    0x00000000007739e0
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `fclose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1000` and is now `0x0`. `rcx` was `0x7739e0` and is now `0x5ffdd0`. `rip` was `0x7ff7845c149c` and is now `0x7ff7845c14a1`. The instruction is 5 bytes long (`e8 2f 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 168, line 78: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7845c14a1 <Load_Myself.Load_Myself_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14a5     <Load_Myself.Load_M…
  rbx 0x7739e0           7813600                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff7845c8150    0x00007ff7845c14b3
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff7845c14a1` and is now `0x7ff7845c14a5`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 168, line 79: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7845c14a5 <Load_Myself.Load_Myself_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14a6     <Load_Myself.Load_M…
* rbx 0x7ff7845c8150     140701054304592        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff7845c14b3    0x00007ff7845c8150
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff7845c8150
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7845c8150`. Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rbx` was `0x7739e0` and is now `0x7ff7845c8150`. `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff7845c14a5` and is now `0x7ff7845c14a6`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `50 81 5c 84 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 168, line 80: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7845c14a6 <Load_Myself.Load_Myself_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14b3     <main+12>
  rbx 0x7ff7845c8150     140701054304592        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7845c14b3`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff7845c14a6` and is now `0x7ff7845c14b3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `b3 14 5c 84 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 168, line 96: `lea rbx, [Bytes]`

*load address of the bytes*

```text
(gdb) x/i $rip
=> 0x7ff7845c14b3 <main+12>:    lea    rbx,[rip+0x5b76]        # 0x7ff7845c7030 <Bytes>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14ba     <main+19>
* rbx 0x7ff7845c7030     140701054300208        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c7030` goes into `rbx`.
- **Registers:**  `rbx` was `0x7ff7845c8150` and is now `0x7ff7845c7030`. `rip` was `0x7ff7845c14b3` and is now `0x7ff7845c14ba`. The instruction is 7 bytes long (`48 8d 1d 76 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 168, line 97: `mov eax, [rbx+0x3C]`

*place of the header*

```text
(gdb) x/i $rip
=> 0x7ff7845c14ba <main+19>:    mov    eax,DWORD PTR [rbx+0x3c]
(gdb) x/4xb 0x7ff7845c706c
0x7ff7845c706c <Bytes+60>:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x80               128                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14bd     <main+22>
  rbx 0x7ff7845c7030     140701054300208        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/4xb 0x7ff7845c706c
0x7ff7845c706c <Bytes+60>:    0x80    0x00    0x00    0x00
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7845c7030`. It calculates `rbx+0x3c` and gets `0x7ff7845c706c`. It copies 4 bytes from the memory at `[rbx+0x3C]` into `eax`. The number is 128 (in hex `0x80`). Before, `eax` held `0`. That old number is gone now. The memory at `[rbx+0x3C]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x80`. `rip` was `0x7ff7845c14ba` and is now `0x7ff7845c14bd`. The instruction is 3 bytes long (`8b 43 3c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7845c706c`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 27 of 168, line 98: `add rbx, rax`

*go to the header*

```text
(gdb) x/i $rip
=> 0x7ff7845c14bd <main+22>:    add    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x80               128                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14c0     <main+25>
* rbx 0x7ff7845c70b0     140701054300336        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7845c7030`. `rax` holds 128 (in hex `0x80`). The processor calculates 0x7ff7845c7030 + 128 = 0x7ff7845c70b0 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7845c7030` and is now `0x7ff7845c70b0`. `rip` was `0x7ff7845c14bd` and is now `0x7ff7845c14c0`. The instruction is 3 bytes long (`48 01 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 168, line 99: `movzx r12d, word [rbx+6]`

*load the number of sections*

```text
(gdb) x/i $rip
=> 0x7ff7845c14c0 <main+25>:    movzx  r12d,WORD PTR [rbx+0x6]
(gdb) x/2xb 0x7ff7845c70b6
0x7ff7845c70b6 <Bytes+134>:    0x13    0x00
(gdb) stepi
(gdb) info registers
  rax 0x80               128                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14c5     <main+30>
  rbx 0x7ff7845c70b0     140701054300336        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x13               19                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/2xb 0x7ff7845c70b6
0x7ff7845c70b6 <Bytes+134>:    0x13    0x00
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7845c70b0`. It calculates `rbx+0x6` and gets `0x7ff7845c70b6`. It takes the small number 19 (in hex `0x13`) from the memory at `[rbx+6]` (2 bytes) and puts it into the larger `r12d` (4 bytes). The new upper bits are filled with 0. The result is 19 (in hex `0x13`).
- **Registers:**  `r12` was `0x1` and is now `0x13`. `rip` was `0x7ff7845c14c0` and is now `0x7ff7845c14c5`. The instruction is 5 bytes long (`44 0f b7 63 06`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7845c70b6`: `13 00`. The lowest byte stands first. Reading does not change them. As a number that is 19 (in hex `0x13`).

#### Step 29 of 168, line 100: `movzx eax, word [rbx+20]`

*size of the second header*

```text
(gdb) x/i $rip
=> 0x7ff7845c14c5 <main+30>:    movzx  eax,WORD PTR [rbx+0x14]
(gdb) x/2xb 0x7ff7845c70c4
0x7ff7845c70c4 <Bytes+148>:    0xf0    0x00
(gdb) stepi
(gdb) info registers
* rax 0xf0               240                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14c9     <main+34>
  rbx 0x7ff7845c70b0     140701054300336        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x13               19                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/2xb 0x7ff7845c70c4
0x7ff7845c70c4 <Bytes+148>:    0xf0    0x00
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7845c70b0`. It calculates `rbx+0x14` and gets `0x7ff7845c70c4`. It takes the small number 240 (in hex `0xf0`) from the memory at `[rbx+20]` (2 bytes) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 240 (in hex `0xf0`).
- **Registers:**  `rax` was `0x80` and is now `0xf0`. `rip` was `0x7ff7845c14c5` and is now `0x7ff7845c14c9`. The instruction is 4 bytes long (`0f b7 43 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7845c70c4`: `f0 00`. The lowest byte stands first. Reading does not change them. As a number that is 240 (in hex `0xf0`).

#### Step 30 of 168, line 101: `lea rbx, [rbx+rax+24]`

*the list begins behind it*

```text
(gdb) x/i $rip
=> 0x7ff7845c14c9 <main+34>:    lea    rbx,[rbx+rax*1+0x18]
(gdb) stepi
(gdb) info registers
  rax 0xf0               240                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14ce     <main.main_Next>
* rbx 0x7ff7845c71b8     140701054300600        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x13               19                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x7ff7845c70b0` and `rax` holds 240 (in hex `0xf0`). The result `0x7ff7845c71b8` goes into `rbx`.
- **Registers:**  `rbx` was `0x7ff7845c70b0` and is now `0x7ff7845c71b8`. `rip` was `0x7ff7845c14c9` and is now `0x7ff7845c14ce`. The instruction is 5 bytes long (`48 8d 5c 03 18`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 168, line 103: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7845c14ce <main.main_Next>:    lea    rcx,[rip+0x1b2e]        # 0x7ff7845c3003 <Text>
(gdb) stepi
(gdb) info registers
  rax 0xf0               240                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d5     <main.main_Next+7>
  rbx 0x7ff7845c71b8     140701054300600        r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff7845c3003     140701054283779        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x13               19                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c3003` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdd0` and is now `0x7ff7845c3003`. `rip` was `0x7ff7845c14ce` and is now `0x7ff7845c14d5`. The instruction is 7 bytes long (`48 8d 0d 2e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 168, line 104: `mov rdx, rbx`

*the name is the first field*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d5 <main.main_Next+7>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0xf0               240                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d8     <main.main_Next+10>
  rbx 0x7ff7845c71b8     140701054300600        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x0                0                      cs     0x33               51
* rdx 0x7ff7845c71b8     140701054300600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x13               19                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff7845c71b8`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7845c71b8`. `rip` was `0x7ff7845c14d5` and is now `0x7ff7845c14d8`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 168, line 105: `mov r8d, [rbx+16]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d8 <main.main_Next+10>:    mov    r8d,DWORD PTR [rbx+0x10]
(gdb) x/4xb 0x7ff7845c71c8
0x7ff7845c71c8 <Bytes+408>:    0x00    0x1a    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xf0               240                  * r8  0x1a00             6656                 * rip    0x7ff7845c14dc     <main.main_Next+14>
  rbx 0x7ff7845c71b8     140701054300600        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff7845c71b8     140701054300600        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x13               19                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/4xb 0x7ff7845c71c8
0x7ff7845c71c8 <Bytes+408>:    0x00    0x1a    0x00    0x00
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7845c71b8`. It calculates `rbx+0x10` and gets `0x7ff7845c71c8`. It copies 4 bytes from the memory at `[rbx+16]` into `r8d`. The number is 6656 (in hex `0x1a00`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[rbx+16]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x1a00`. `rip` was `0x7ff7845c14d8` and is now `0x7ff7845c14dc`. The instruction is 4 bytes long (`44 8b 43 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7845c71c8`: `00 1a 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6656 (in hex `0x1a00`).

#### Step 34 of 168, line 106: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7845c14dc <main.main_Next+14>:    call   0x7ff7845c2640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e1     <main.main_Next+19>
  rbx 0x7ff7845c71b8     140701054300600      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x13               19                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71b8
0x5ffe60:    0x0000000000001a00    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf0` and is now `0x16`. `rcx` was `0x7ff7845c3003` and is now `0x5ffda0`. `rdx` was `0x7ff7845c71b8` and is now `0x10000`. `r8` was `0x1a00` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa6c`. `r11` was `0x246` and is now `0x5ffca0`. `rip` was `0x7ff7845c14dc` and is now `0x7ff7845c14e1`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 168, line 107: `add rbx, 40`

*every entry has 40 bytes*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e1 <main.main_Next+19>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e5     <main.main_Next+23>
* rbx 0x7ff7845c71e0     140701054300640        r9  0x2042             8258                 * eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x13               19                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71b8
0x5ffe60:    0x0000000000001a00    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7845c71b8`. The processor calculates 0x7ff7845c71b8 + 40 = 0x7ff7845c71e0 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7845c71b8` and is now `0x7ff7845c71e0`. `rip` was `0x7ff7845c14e1` and is now `0x7ff7845c14e5`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 168, line 108: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e5 <main.main_Next+23>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e8     <main.main_Next+26>
  rbx 0x7ff7845c71e0     140701054300640        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x12               18                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71b8
0x5ffe60:    0x0000000000001a00    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 19 (in hex `0x13`). `dec` subtracts 1, and now it holds 18 (in hex `0x12`).
- **Registers:**  `r12` was `0x13` and is now `0x12`. `rip` was `0x7ff7845c14e5` and is now `0x7ff7845c14e8`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 168, line 109: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e8 <main.main_Next+26>:    jne    0x7ff7845c14ce <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14ce     <main.main_Next>
  rbx 0x7ff7845c71e0     140701054300640        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x12               18                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71b8
0x5ffe60:    0x0000000000001a00    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7845c14e8` and is now `0x7ff7845c14ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 168, line 103: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7845c14ce <main.main_Next>:    lea    rcx,[rip+0x1b2e]        # 0x7ff7845c3003 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d5     <main.main_Next+7>
  rbx 0x7ff7845c71e0     140701054300640        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x12               18                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71b8
0x5ffe60:    0x0000000000001a00    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c3003` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7845c3003`. `rip` was `0x7ff7845c14ce` and is now `0x7ff7845c14d5`. The instruction is 7 bytes long (`48 8d 0d 2e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 168, line 104: `mov rdx, rbx`

*the name is the first field*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d5 <main.main_Next+7>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d8     <main.main_Next+10>
  rbx 0x7ff7845c71e0     140701054300640        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x7ff7845c71e0     140701054300640        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x12               18                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71b8
0x5ffe60:    0x0000000000001a00    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff7845c71e0`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7845c71e0`. `rip` was `0x7ff7845c14d5` and is now `0x7ff7845c14d8`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 168, line 105: `mov r8d, [rbx+16]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d8 <main.main_Next+10>:    mov    r8d,DWORD PTR [rbx+0x10]
(gdb) x/4xb 0x7ff7845c71f0
0x7ff7845c71f0 <Bytes+448>:    0x00    0x02    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x16               22                   * r8  0x200              512                  * rip    0x7ff7845c14dc     <main.main_Next+14>
  rbx 0x7ff7845c71e0     140701054300640        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x7ff7845c71e0     140701054300640        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x12               18                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71b8
0x5ffe60:    0x0000000000001a00    0x0000000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/4xb 0x7ff7845c71f0
0x7ff7845c71f0 <Bytes+448>:    0x00    0x02    0x00    0x00
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7845c71e0`. It calculates `rbx+0x10` and gets `0x7ff7845c71f0`. It copies 4 bytes from the memory at `[rbx+16]` into `r8d`. The number is 512 (in hex `0x200`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[rbx+16]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x200`. `rip` was `0x7ff7845c14d8` and is now `0x7ff7845c14dc`. The instruction is 4 bytes long (`44 8b 43 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7845c71f0`: `00 02 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 512 (in hex `0x200`).

#### Step 41 of 168, line 106: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7845c14dc <main.main_Next+14>:    call   0x7ff7845c2640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e1     <main.main_Next+19>
  rbx 0x7ff7845c71e0     140701054300640        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x12               18                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71e0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7845c3003` and is now `0x5ffda0`. `rdx` was `0x7ff7845c71e0` and is now `0x10000`. `r8` was `0x200` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa6c` and is now `0x5ffa6d`. `rip` was `0x7ff7845c14dc` and is now `0x7ff7845c14e1`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 168, line 107: `add rbx, 40`

*every entry has 40 bytes*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e1 <main.main_Next+19>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e5     <main.main_Next+23>
* rbx 0x7ff7845c7208     140701054300680        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x12               18                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71e0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7845c71e0`. The processor calculates 0x7ff7845c71e0 + 40 = 0x7ff7845c7208 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7845c71e0` and is now `0x7ff7845c7208`. `rip` was `0x7ff7845c14e1` and is now `0x7ff7845c14e5`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 168, line 108: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e5 <main.main_Next+23>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e8     <main.main_Next+26>
  rbx 0x7ff7845c7208     140701054300680        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x11               17                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71e0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 18 (in hex `0x12`). `dec` subtracts 1, and now it holds 17 (in hex `0x11`).
- **Registers:**  `r12` was `0x12` and is now `0x11`. `rip` was `0x7ff7845c14e5` and is now `0x7ff7845c14e8`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 168, line 109: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e8 <main.main_Next+26>:    jne    0x7ff7845c14ce <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14ce     <main.main_Next>
  rbx 0x7ff7845c7208     140701054300680        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x11               17                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71e0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7845c14e8` and is now `0x7ff7845c14ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 168, line 103: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7845c14ce <main.main_Next>:    lea    rcx,[rip+0x1b2e]        # 0x7ff7845c3003 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d5     <main.main_Next+7>
  rbx 0x7ff7845c7208     140701054300680        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x11               17                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71e0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c3003` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7845c3003`. `rip` was `0x7ff7845c14ce` and is now `0x7ff7845c14d5`. The instruction is 7 bytes long (`48 8d 0d 2e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 168, line 104: `mov rdx, rbx`

*the name is the first field*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d5 <main.main_Next+7>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d8     <main.main_Next+10>
  rbx 0x7ff7845c7208     140701054300680        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x7ff7845c7208     140701054300680        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x11               17                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71e0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff7845c7208`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7845c7208`. `rip` was `0x7ff7845c14d5` and is now `0x7ff7845c14d8`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 168, line 105: `mov r8d, [rbx+16]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d8 <main.main_Next+10>:    mov    r8d,DWORD PTR [rbx+0x10]
(gdb) x/4xb 0x7ff7845c7218
0x7ff7845c7218 <Bytes+488>:    0x00    0x0c    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x16               22                   * r8  0xc00              3072                 * rip    0x7ff7845c14dc     <main.main_Next+14>
  rbx 0x7ff7845c7208     140701054300680        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x7ff7845c7208     140701054300680        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x11               17                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c71e0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/4xb 0x7ff7845c7218
0x7ff7845c7218 <Bytes+488>:    0x00    0x0c    0x00    0x00
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7845c7208`. It calculates `rbx+0x10` and gets `0x7ff7845c7218`. It copies 4 bytes from the memory at `[rbx+16]` into `r8d`. The number is 3072 (in hex `0xc00`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[rbx+16]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xc00`. `rip` was `0x7ff7845c14d8` and is now `0x7ff7845c14dc`. The instruction is 4 bytes long (`44 8b 43 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7845c7218`: `00 0c 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 3072 (in hex `0xc00`).

#### Step 48 of 168, line 106: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7845c14dc <main.main_Next+14>:    call   0x7ff7845c2640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e1     <main.main_Next+19>
  rbx 0x7ff7845c7208     140701054300680        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x11               17                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7208
0x5ffe60:    0x0000000000000c00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7845c3003` and is now `0x5ffda0`. `rdx` was `0x7ff7845c7208` and is now `0x10000`. `r8` was `0xc00` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa6d` and is now `0x5ffa6c`. `rip` was `0x7ff7845c14dc` and is now `0x7ff7845c14e1`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 168, line 107: `add rbx, 40`

*every entry has 40 bytes*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e1 <main.main_Next+19>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e5     <main.main_Next+23>
* rbx 0x7ff7845c7230     140701054300720        r9  0x2042             8258                 * eflags 0x216              [ PF AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x11               17                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7208
0x5ffe60:    0x0000000000000c00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7845c7208`. The processor calculates 0x7ff7845c7208 + 40 = 0x7ff7845c7230 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7845c7208` and is now `0x7ff7845c7230`. `rip` was `0x7ff7845c14e1` and is now `0x7ff7845c14e5`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 168, line 108: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e5 <main.main_Next+23>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e8     <main.main_Next+26>
  rbx 0x7ff7845c7230     140701054300720        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x10               16                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7208
0x5ffe60:    0x0000000000000c00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 17 (in hex `0x11`). `dec` subtracts 1, and now it holds 16 (in hex `0x10`).
- **Registers:**  `r12` was `0x11` and is now `0x10`. `rip` was `0x7ff7845c14e5` and is now `0x7ff7845c14e8`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 168, line 109: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e8 <main.main_Next+26>:    jne    0x7ff7845c14ce <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14ce     <main.main_Next>
  rbx 0x7ff7845c7230     140701054300720        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7208
0x5ffe60:    0x0000000000000c00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7845c14e8` and is now `0x7ff7845c14ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 168, line 103: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7845c14ce <main.main_Next>:    lea    rcx,[rip+0x1b2e]        # 0x7ff7845c3003 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d5     <main.main_Next+7>
  rbx 0x7ff7845c7230     140701054300720        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7208
0x5ffe60:    0x0000000000000c00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c3003` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7845c3003`. `rip` was `0x7ff7845c14ce` and is now `0x7ff7845c14d5`. The instruction is 7 bytes long (`48 8d 0d 2e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 168, line 104: `mov rdx, rbx`

*the name is the first field*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d5 <main.main_Next+7>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d8     <main.main_Next+10>
  rbx 0x7ff7845c7230     140701054300720        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x7ff7845c7230     140701054300720        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7208
0x5ffe60:    0x0000000000000c00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff7845c7230`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7845c7230`. `rip` was `0x7ff7845c14d5` and is now `0x7ff7845c14d8`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 168, line 105: `mov r8d, [rbx+16]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d8 <main.main_Next+10>:    mov    r8d,DWORD PTR [rbx+0x10]
(gdb) x/4xb 0x7ff7845c7240
0x7ff7845c7240 <Bytes+528>:    0x00    0x04    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x16               22                   * r8  0x400              1024                 * rip    0x7ff7845c14dc     <main.main_Next+14>
  rbx 0x7ff7845c7230     140701054300720        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x7ff7845c7230     140701054300720        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7208
0x5ffe60:    0x0000000000000c00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/4xb 0x7ff7845c7240
0x7ff7845c7240 <Bytes+528>:    0x00    0x04    0x00    0x00
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7845c7230`. It calculates `rbx+0x10` and gets `0x7ff7845c7240`. It copies 4 bytes from the memory at `[rbx+16]` into `r8d`. The number is 1024 (in hex `0x400`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[rbx+16]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x400`. `rip` was `0x7ff7845c14d8` and is now `0x7ff7845c14dc`. The instruction is 4 bytes long (`44 8b 43 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7845c7240`: `00 04 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 1024 (in hex `0x400`).

#### Step 55 of 168, line 106: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7845c14dc <main.main_Next+14>:    call   0x7ff7845c2640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e1     <main.main_Next+19>
  rbx 0x7ff7845c7230     140701054300720        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7230
0x5ffe60:    0x0000000000000400    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7845c3003` and is now `0x5ffda0`. `rdx` was `0x7ff7845c7230` and is now `0x10000`. `r8` was `0x400` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff7845c14dc` and is now `0x7ff7845c14e1`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 168, line 107: `add rbx, 40`

*every entry has 40 bytes*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e1 <main.main_Next+19>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e5     <main.main_Next+23>
* rbx 0x7ff7845c7258     140701054300760        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x10               16                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7230
0x5ffe60:    0x0000000000000400    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7845c7230`. The processor calculates 0x7ff7845c7230 + 40 = 0x7ff7845c7258 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7845c7230` and is now `0x7ff7845c7258`. `rip` was `0x7ff7845c14e1` and is now `0x7ff7845c14e5`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 168, line 108: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e5 <main.main_Next+23>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e8     <main.main_Next+26>
  rbx 0x7ff7845c7258     140701054300760        r9  0x2042             8258                 * eflags 0x216              [ PF AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0xf                15                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7230
0x5ffe60:    0x0000000000000400    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 16 (in hex `0x10`). `dec` subtracts 1, and now it holds 15 (in hex `0xf`).
- **Registers:**  `r12` was `0x10` and is now `0xf`. `rip` was `0x7ff7845c14e5` and is now `0x7ff7845c14e8`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 168, line 109: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e8 <main.main_Next+26>:    jne    0x7ff7845c14ce <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14ce     <main.main_Next>
  rbx 0x7ff7845c7258     140701054300760        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xf                15                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7230
0x5ffe60:    0x0000000000000400    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7845c14e8` and is now `0x7ff7845c14ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 168, line 103: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7845c14ce <main.main_Next>:    lea    rcx,[rip+0x1b2e]        # 0x7ff7845c3003 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d5     <main.main_Next+7>
  rbx 0x7ff7845c7258     140701054300760        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
* rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xf                15                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7230
0x5ffe60:    0x0000000000000400    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c3003` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7845c3003`. `rip` was `0x7ff7845c14ce` and is now `0x7ff7845c14d5`. The instruction is 7 bytes long (`48 8d 0d 2e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 168, line 104: `mov rdx, rbx`

*the name is the first field*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d5 <main.main_Next+7>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d8     <main.main_Next+10>
  rbx 0x7ff7845c7258     140701054300760        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x7ff7845c7258     140701054300760        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xf                15                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7230
0x5ffe60:    0x0000000000000400    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff7845c7258`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7845c7258`. `rip` was `0x7ff7845c14d5` and is now `0x7ff7845c14d8`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 168, line 105: `mov r8d, [rbx+16]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d8 <main.main_Next+10>:    mov    r8d,DWORD PTR [rbx+0x10]
(gdb) x/4xb 0x7ff7845c7268
0x7ff7845c7268 <Bytes+568>:    0x00    0x02    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x16               22                   * r8  0x200              512                  * rip    0x7ff7845c14dc     <main.main_Next+14>
  rbx 0x7ff7845c7258     140701054300760        r9  0x2042             8258                   eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x7ff7845c7258     140701054300760        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xf                15                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7230
0x5ffe60:    0x0000000000000400    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/4xb 0x7ff7845c7268
0x7ff7845c7268 <Bytes+568>:    0x00    0x02    0x00    0x00
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7845c7258`. It calculates `rbx+0x10` and gets `0x7ff7845c7268`. It copies 4 bytes from the memory at `[rbx+16]` into `r8d`. The number is 512 (in hex `0x200`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[rbx+16]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x200`. `rip` was `0x7ff7845c14d8` and is now `0x7ff7845c14dc`. The instruction is 4 bytes long (`44 8b 43 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7845c7268`: `00 02 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 512 (in hex `0x200`).

#### Step 62 of 168, line 106: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7845c14dc <main.main_Next+14>:    call   0x7ff7845c2640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e1     <main.main_Next+19>
  rbx 0x7ff7845c7258     140701054300760        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xf                15                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7258
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7845c3003` and is now `0x5ffda0`. `rdx` was `0x7ff7845c7258` and is now `0x10000`. `r8` was `0x200` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa6c` and is now `0x5ffa6d`. `rip` was `0x7ff7845c14dc` and is now `0x7ff7845c14e1`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 168, line 107: `add rbx, 40`

*every entry has 40 bytes*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e1 <main.main_Next+19>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e5     <main.main_Next+23>
* rbx 0x7ff7845c7280     140701054300800        r9  0x2042             8258                 * eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xf                15                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7258
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7845c7258`. The processor calculates 0x7ff7845c7258 + 40 = 0x7ff7845c7280 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7845c7258` and is now `0x7ff7845c7280`. `rip` was `0x7ff7845c14e1` and is now `0x7ff7845c14e5`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 168, line 108: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e5 <main.main_Next+23>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e8     <main.main_Next+26>
  rbx 0x7ff7845c7280     140701054300800        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0xe                14                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7258
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 15 (in hex `0xf`). `dec` subtracts 1, and now it holds 14 (in hex `0xe`).
- **Registers:**  `r12` was `0xf` and is now `0xe`. `rip` was `0x7ff7845c14e5` and is now `0x7ff7845c14e8`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 168, line 109: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e8 <main.main_Next+26>:    jne    0x7ff7845c14ce <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14ce     <main.main_Next>
  rbx 0x7ff7845c7280     140701054300800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xe                14                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7258
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7845c14e8` and is now `0x7ff7845c14ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 168, line 103: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7845c14ce <main.main_Next>:    lea    rcx,[rip+0x1b2e]        # 0x7ff7845c3003 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d5     <main.main_Next+7>
  rbx 0x7ff7845c7280     140701054300800        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xe                14                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7258
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c3003` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7845c3003`. `rip` was `0x7ff7845c14ce` and is now `0x7ff7845c14d5`. The instruction is 7 bytes long (`48 8d 0d 2e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 168, line 104: `mov rdx, rbx`

*the name is the first field*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d5 <main.main_Next+7>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d8     <main.main_Next+10>
  rbx 0x7ff7845c7280     140701054300800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x7ff7845c7280     140701054300800        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xe                14                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7258
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff7845c7280`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7845c7280`. `rip` was `0x7ff7845c14d5` and is now `0x7ff7845c14d8`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 168, line 105: `mov r8d, [rbx+16]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d8 <main.main_Next+10>:    mov    r8d,DWORD PTR [rbx+0x10]
(gdb) x/4xb 0x7ff7845c7290
0x7ff7845c7290 <Bytes+608>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x16               22                   * r8  0x0                0                    * rip    0x7ff7845c14dc     <main.main_Next+14>
  rbx 0x7ff7845c7280     140701054300800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x7ff7845c7280     140701054300800        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xe                14                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7258
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/4xb 0x7ff7845c7290
0x7ff7845c7290 <Bytes+608>:    0x00    0x00    0x00    0x00
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7845c7280`. It calculates `rbx+0x10` and gets `0x7ff7845c7290`. It copies 4 bytes from the memory at `[rbx+16]` into `r8d`. The number is `0`. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[rbx+16]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff7845c14d8` and is now `0x7ff7845c14dc`. The instruction is 4 bytes long (`44 8b 43 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7845c7290`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 69 of 168, line 106: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7845c14dc <main.main_Next+14>:    call   0x7ff7845c2640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e1     <main.main_Next+19>
  rbx 0x7ff7845c7280     140701054300800        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xe                14                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7280
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7845c3003` and is now `0x5ffda0`. `rdx` was `0x7ff7845c7280` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa6d` and is now `0x5ffa6f`. `rip` was `0x7ff7845c14dc` and is now `0x7ff7845c14e1`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 70 of 168, line 107: `add rbx, 40`

*every entry has 40 bytes*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e1 <main.main_Next+19>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e5     <main.main_Next+23>
* rbx 0x7ff7845c72a8     140701054300840        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xe                14                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7280
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7845c7280`. The processor calculates 0x7ff7845c7280 + 40 = 0x7ff7845c72a8 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7845c7280` and is now `0x7ff7845c72a8`. `rip` was `0x7ff7845c14e1` and is now `0x7ff7845c14e5`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 168, line 108: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e5 <main.main_Next+23>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e8     <main.main_Next+26>
  rbx 0x7ff7845c72a8     140701054300840        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0xd                13                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7280
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 14 (in hex `0xe`). `dec` subtracts 1, and now it holds 13 (in hex `0xd`).
- **Registers:**  `r12` was `0xe` and is now `0xd`. `rip` was `0x7ff7845c14e5` and is now `0x7ff7845c14e8`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 168, line 109: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e8 <main.main_Next+26>:    jne    0x7ff7845c14ce <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14ce     <main.main_Next>
  rbx 0x7ff7845c72a8     140701054300840        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xd                13                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7280
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7845c14e8` and is now `0x7ff7845c14ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 168, line 103: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7845c14ce <main.main_Next>:    lea    rcx,[rip+0x1b2e]        # 0x7ff7845c3003 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d5     <main.main_Next+7>
  rbx 0x7ff7845c72a8     140701054300840        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xd                13                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7280
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c3003` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7845c3003`. `rip` was `0x7ff7845c14ce` and is now `0x7ff7845c14d5`. The instruction is 7 bytes long (`48 8d 0d 2e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 168, line 104: `mov rdx, rbx`

*the name is the first field*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d5 <main.main_Next+7>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d8     <main.main_Next+10>
  rbx 0x7ff7845c72a8     140701054300840        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x7ff7845c72a8     140701054300840        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xd                13                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7280
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff7845c72a8`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7845c72a8`. `rip` was `0x7ff7845c14d5` and is now `0x7ff7845c14d8`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 168, line 105: `mov r8d, [rbx+16]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d8 <main.main_Next+10>:    mov    r8d,DWORD PTR [rbx+0x10]
(gdb) x/4xb 0x7ff7845c72b8
0x7ff7845c72b8 <Bytes+648>:    0x00    0x0a    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x16               22                   * r8  0xa00              2560                 * rip    0x7ff7845c14dc     <main.main_Next+14>
  rbx 0x7ff7845c72a8     140701054300840        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x7ff7845c72a8     140701054300840        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xd                13                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c7280
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/4xb 0x7ff7845c72b8
0x7ff7845c72b8 <Bytes+648>:    0x00    0x0a    0x00    0x00
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7845c72a8`. It calculates `rbx+0x10` and gets `0x7ff7845c72b8`. It copies 4 bytes from the memory at `[rbx+16]` into `r8d`. The number is 2560 (in hex `0xa00`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[rbx+16]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xa00`. `rip` was `0x7ff7845c14d8` and is now `0x7ff7845c14dc`. The instruction is 4 bytes long (`44 8b 43 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7845c72b8`: `00 0a 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2560 (in hex `0xa00`).

#### Step 76 of 168, line 106: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7845c14dc <main.main_Next+14>:    call   0x7ff7845c2640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e1     <main.main_Next+19>
  rbx 0x7ff7845c72a8     140701054300840        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xd                13                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72a8
0x5ffe60:    0x0000000000000a00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7845c3003` and is now `0x5ffda0`. `rdx` was `0x7ff7845c72a8` and is now `0x10000`. `r8` was `0xa00` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa6f` and is now `0x5ffa6c`. `rip` was `0x7ff7845c14dc` and is now `0x7ff7845c14e1`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 77 of 168, line 107: `add rbx, 40`

*every entry has 40 bytes*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e1 <main.main_Next+19>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e5     <main.main_Next+23>
* rbx 0x7ff7845c72d0     140701054300880        r9  0x2042             8258                 * eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xd                13                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72a8
0x5ffe60:    0x0000000000000a00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7845c72a8`. The processor calculates 0x7ff7845c72a8 + 40 = 0x7ff7845c72d0 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7845c72a8` and is now `0x7ff7845c72d0`. `rip` was `0x7ff7845c14e1` and is now `0x7ff7845c14e5`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 168, line 108: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e5 <main.main_Next+23>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e8     <main.main_Next+26>
  rbx 0x7ff7845c72d0     140701054300880        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0xc                12                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72a8
0x5ffe60:    0x0000000000000a00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 13 (in hex `0xd`). `dec` subtracts 1, and now it holds 12 (in hex `0xc`).
- **Registers:**  `r12` was `0xd` and is now `0xc`. `rip` was `0x7ff7845c14e5` and is now `0x7ff7845c14e8`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 168, line 109: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e8 <main.main_Next+26>:    jne    0x7ff7845c14ce <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14ce     <main.main_Next>
  rbx 0x7ff7845c72d0     140701054300880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc                12                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72a8
0x5ffe60:    0x0000000000000a00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7845c14e8` and is now `0x7ff7845c14ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 168, line 103: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7845c14ce <main.main_Next>:    lea    rcx,[rip+0x1b2e]        # 0x7ff7845c3003 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d5     <main.main_Next+7>
  rbx 0x7ff7845c72d0     140701054300880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc                12                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72a8
0x5ffe60:    0x0000000000000a00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c3003` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7845c3003`. `rip` was `0x7ff7845c14ce` and is now `0x7ff7845c14d5`. The instruction is 7 bytes long (`48 8d 0d 2e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 168, line 104: `mov rdx, rbx`

*the name is the first field*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d5 <main.main_Next+7>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d8     <main.main_Next+10>
  rbx 0x7ff7845c72d0     140701054300880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x7ff7845c72d0     140701054300880        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc                12                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72a8
0x5ffe60:    0x0000000000000a00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff7845c72d0`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7845c72d0`. `rip` was `0x7ff7845c14d5` and is now `0x7ff7845c14d8`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 168, line 105: `mov r8d, [rbx+16]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d8 <main.main_Next+10>:    mov    r8d,DWORD PTR [rbx+0x10]
(gdb) x/4xb 0x7ff7845c72e0
0x7ff7845c72e0 <Bytes+688>:    0x00    0x02    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x16               22                   * r8  0x200              512                  * rip    0x7ff7845c14dc     <main.main_Next+14>
  rbx 0x7ff7845c72d0     140701054300880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x7ff7845c72d0     140701054300880        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc                12                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72a8
0x5ffe60:    0x0000000000000a00    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/4xb 0x7ff7845c72e0
0x7ff7845c72e0 <Bytes+688>:    0x00    0x02    0x00    0x00
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7845c72d0`. It calculates `rbx+0x10` and gets `0x7ff7845c72e0`. It copies 4 bytes from the memory at `[rbx+16]` into `r8d`. The number is 512 (in hex `0x200`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[rbx+16]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x200`. `rip` was `0x7ff7845c14d8` and is now `0x7ff7845c14dc`. The instruction is 4 bytes long (`44 8b 43 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7845c72e0`: `00 02 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 512 (in hex `0x200`).

#### Step 83 of 168, line 106: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7845c14dc <main.main_Next+14>:    call   0x7ff7845c2640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e1     <main.main_Next+19>
  rbx 0x7ff7845c72d0     140701054300880        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc                12                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72d0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7845c3003` and is now `0x5ffda0`. `rdx` was `0x7ff7845c72d0` and is now `0x10000`. `r8` was `0x200` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa6c` and is now `0x5ffa6d`. `rip` was `0x7ff7845c14dc` and is now `0x7ff7845c14e1`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 84 of 168, line 107: `add rbx, 40`

*every entry has 40 bytes*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e1 <main.main_Next+19>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e5     <main.main_Next+23>
* rbx 0x7ff7845c72f8     140701054300920        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xc                12                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72d0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7845c72d0`. The processor calculates 0x7ff7845c72d0 + 40 = 0x7ff7845c72f8 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7845c72d0` and is now `0x7ff7845c72f8`. `rip` was `0x7ff7845c14e1` and is now `0x7ff7845c14e5`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 168, line 108: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e5 <main.main_Next+23>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e8     <main.main_Next+26>
  rbx 0x7ff7845c72f8     140701054300920        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0xb                11                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72d0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 12 (in hex `0xc`). `dec` subtracts 1, and now it holds 11 (in hex `0xb`).
- **Registers:**  `r12` was `0xc` and is now `0xb`. `rip` was `0x7ff7845c14e5` and is now `0x7ff7845c14e8`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 168, line 109: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e8 <main.main_Next+26>:    jne    0x7ff7845c14ce <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14ce     <main.main_Next>
  rbx 0x7ff7845c72f8     140701054300920        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72d0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7845c14e8` and is now `0x7ff7845c14ce`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 168, line 103: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7845c14ce <main.main_Next>:    lea    rcx,[rip+0x1b2e]        # 0x7ff7845c3003 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d5     <main.main_Next+7>
  rbx 0x7ff7845c72f8     140701054300920        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72d0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7845c3003` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7845c3003`. `rip` was `0x7ff7845c14ce` and is now `0x7ff7845c14d5`. The instruction is 7 bytes long (`48 8d 0d 2e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 168, line 104: `mov rdx, rbx`

*the name is the first field*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d5 <main.main_Next+7>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14d8     <main.main_Next+10>
  rbx 0x7ff7845c72f8     140701054300920        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x7ff7845c72f8     140701054300920        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72d0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x7ff7845c72f8`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff7845c72f8`. `rip` was `0x7ff7845c14d5` and is now `0x7ff7845c14d8`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 168, line 105: `mov r8d, [rbx+16]`

*load the size in the file*

```text
(gdb) x/i $rip
=> 0x7ff7845c14d8 <main.main_Next+10>:    mov    r8d,DWORD PTR [rbx+0x10]
(gdb) x/4xb 0x7ff7845c7308
0x7ff7845c7308 <Bytes+728>:    0x00    0x06    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x16               22                   * r8  0x600              1536                 * rip    0x7ff7845c14dc     <main.main_Next+14>
  rbx 0x7ff7845c72f8     140701054300920        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7845c3003     140701054283779        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x7ff7845c72f8     140701054300920        r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72d0
0x5ffe60:    0x0000000000000200    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/4xb 0x7ff7845c7308
0x7ff7845c7308 <Bytes+728>:    0x00    0x06    0x00    0x00
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7845c72f8`. It calculates `rbx+0x10` and gets `0x7ff7845c7308`. It copies 4 bytes from the memory at `[rbx+16]` into `r8d`. The number is 1536 (in hex `0x600`). Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. The memory at `[rbx+16]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x600`. `rip` was `0x7ff7845c14d8` and is now `0x7ff7845c14dc`. The instruction is 4 bytes long (`44 8b 43 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7845c7308`: `00 06 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 1536 (in hex `0x600`).

#### Step 90 of 168, line 106: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7845c14dc <main.main_Next+14>:    call   0x7ff7845c2640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e1     <main.main_Next+19>
  rbx 0x7ff7845c72f8     140701054300920        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72f8
0x5ffe60:    0x0000000000000600    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7845c3003` and is now `0x5ffda0`. `rdx` was `0x7ff7845c72f8` and is now `0x10000`. `r8` was `0x600` and is now `0x7ffffffffffffffc`. `r10` was `0x5ffa6d` and is now `0x5ffa6c`. `rip` was `0x7ff7845c14dc` and is now `0x7ff7845c14e1`. The instruction is 5 bytes long (`e8 5f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 168, line 107: `add rbx, 40`

*every entry has 40 bytes*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e1 <main.main_Next+19>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e5     <main.main_Next+23>
* rbx 0x7ff7845c7320     140701054300960        r9  0x2042             8258                 * eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xb                11                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72f8
0x5ffe60:    0x0000000000000600    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7845c72f8`. The processor calculates 0x7ff7845c72f8 + 40 = 0x7ff7845c7320 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7845c72f8` and is now `0x7ff7845c7320`. `rip` was `0x7ff7845c14e1` and is now `0x7ff7845c14e5`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 168, line 108: `dec r12d`

*one entry less*

```text
(gdb) x/i $rip
=> 0x7ff7845c14e5 <main.main_Next+23>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7845c14e8     <main.main_Next+26>
  rbx 0x7ff7845c7320     140701054300960        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0xa                10                     ds     0x2b               43
  rdi 0x41               65                     r13 0x76df80           7790464                es     0x2b               43
  rbp 0x7ff7845c8158     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x76def0           7790320                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7845c8150    0x00007ff7845c72f8
0x5ffe60:    0x0000000000000600    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff7845c8150    0x00007ff7845c10c9
(gdb) x/21xb 0x7ff7845c3000
0x7ff7845c3000 <__data_start__>:    0x72    0x62    0x00    0x25    0x2d    0x38    0x2e    0x38
0x7ff7845c3008 <Text+5>:    0x73    0x20    0x25    0x36    0x64    0x20    0x62    0x79
0x7ff7845c3010 <Text+13>:    0x74    0x65    0x73    0x0a    0x00
```

- **What:** `r12d` held 11 (in hex `0xb`). `dec` subtracts 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `r12` was `0xb` and is now `0xa`. `rip` was `0x7ff7845c14e5` and is now `0x7ff7845c14e8`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 92 of the 168 steps of `sections`.** You find all of them in the extra book [46-exe.pdf](../textbook/steps/46-exe.pdf).

---

## More Programs

The extra book [46-exe.pdf](../textbook/steps/46-exe.pdf) shows the steps of the other programs of this chapter, too: `broken` (12), `fixed` (11), `kind` (135), `order` (11).

[Back to Week 65](WEEK065.md)
