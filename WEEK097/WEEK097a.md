# Week 97a: Every Line and Every Step in GDB

This is the second notebook of [Week 97](WEEK097.md), *A Tour of the Real FighterVex: Reading a Large Program*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `order.asm`: the source code

```nasm
;
; FILE: order.asm
;
; DESCRIPTION:
; Solution: tells new packets from old ones, also after 65535.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Numbers:
  dw        65533, 65534, 65535, 1, 0, 2                        ; as they arrive
Numbers_End:
Form_New:
  db        "%5d is new", 10, 0                                 ; line for a new packet
Form_Old:
  db        "%5d comes too late", 10, 0                         ; line for an old packet

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Sorts out packets that come too late.
;
; @details After 65535 comes 0, because the number has 16 bits.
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
  lea       rbx, [Numbers]                                      ; begin with the first packet
  movzx     r12d, word [rbx]                                    ; load its number
  dec       r12d                                                ; the one before was the last one
.main_Next:
  movzx     r13d, word [rbx]                                    ; load the number of the packet
  mov       eax, r13d                                           ; copy it
  sub       eax, r12d                                           ; how far is it from the newest?
  cmp       ax, 0                                               ; only 16 bits, with a sign
  jle       .main_Late                                          ; branch if it is not newer
  mov       r12d, r13d                                          ; it is the newest one now
  lea       rcx, [Form_New]                                     ; load address of the line
  jmp       .main_Show                                          ; show it
.main_Late:
  lea       rcx, [Form_Old]                                     ; load address of the line
.main_Show:
  mov       edx, r13d                                           ; load the number
  call      printf                                              ; write the line
  add       rbx, 2                                              ; go to the next packet
  lea       rax, [Numbers_End]                                  ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                          | **What it does**                                             |
| -------- | --------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                     | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`           | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern printf`                   | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`                     | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 24       | `section .data`                   | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Numbers:`                        | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 26       | `dw 65533, 65534, 65535, 1, 0, 2` | It writes 6 numbers into memory. `dw` means 2 bytes for each number. |
| 27       | `Numbers_End:`                    | A name for the memory that follows. In the code, `Numbers_End` is the address of its first byte, and `[Numbers_End]` is what lies there. |
| 28       | `Form_New:`                       | A name for the memory that follows. In the code, `Form_New` is the address of its first byte, and `[Form_New]` is what lies there. |
| 29       | `db "%5d is new", 10, 0`          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `Form_Old:`                       | A name for the memory that follows. In the code, `Form_Old` is the address of its first byte, and `[Form_Old]` is what lies there. |
| 31       | `db "%5d comes too late", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                   | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `main:`                           | The function `main` begins here. What it does: Sorts out packets that come too late. |
| 48       | `.main_Push_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 49       | `push rbx`                        | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 50       | `push r12`                        | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `push r13`                        | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 52       | `sub rsp, 32`                     | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 53       | `lea rbx, [Numbers]`              | It works out the address of `Numbers` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `movzx r12d, word [rbx]`          | It copies the number in memory at the address in `rbx` (2 bytes) into the larger register `r12d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 55       | `dec r12d`                        | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 56       | `.main_Next:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 57       | `movzx r13d, word [rbx]`          | It copies the number in memory at the address in `rbx` (2 bytes) into the larger register `r13d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 58       | `mov eax, r13d`                   | It copies the number in `r13d` into `eax`. `r13d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 59       | `sub eax, r12d`                   | It subtracts the number in `r12d` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 60       | `cmp ax, 0`                       | It compares the number in `ax` (2 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 61       | `jle .main_Late`                  | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Late`. If no, it simply goes on with the next line. |
| 62       | `mov r12d, r13d`                  | It copies the number in `r13d` into `r12d`. `r13d` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 63       | `lea rcx, [Form_New]`             | It works out the address of `Form_New` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `jmp .main_Show`                  | It jumps to `.main_Show`, always, without a question. The program goes on there. No flag changes. |
| 65       | `.main_Late:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Late`. |
| 66       | `lea rcx, [Form_Old]`             | It works out the address of `Form_Old` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `.main_Show:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 68       | `mov edx, r13d`                   | It copies the number in `r13d` into `edx`. `r13d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 69       | `call printf`                     | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 70       | `add rbx, 2`                      | It adds the number 2 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 71       | `lea rax, [Numbers_End]`          | It works out the address of `Numbers_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 72       | `cmp rbx, rax`                    | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 73       | `jb .main_Next`                   | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 74       | `.main_Pop_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 75       | `xor eax, eax`                    | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 76       | `add rsp, 32`                     | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 77       | `pop r13`                         | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 78       | `pop r12`                         | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 79       | `pop rbx`                         | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 80       | `ret`                             | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `order` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK097
PS> ..\engine\build.ps1 order
Built: order.exe
PS> gdb -q .\order.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7c1bc1450 in main ()
(gdb) x/i $rip
=> 0x7ff7c1bc1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 97 order
```

#### Step 1 of 95, line 49: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1f535d0     140702087722448        r8  0x652e20           6630944              * rip    0x7ff7c1bc1451     <main+1>
  rbx 0x7ff7c1f53490     140702087722128        r9  0x64f4b8           6616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7c1cd80c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7c1f53490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7c1bc1450` and is now `0x7ff7c1bc1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 f5 c1 f7 7f 00 00`. As a number that is `0x7ff7c1f53490`.

#### Step 2 of 95, line 50: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1f535d0     140702087722448        r8  0x652e20           6630944              * rip    0x7ff7c1bc1453     <main+3>
  rbx 0x7ff7c1f53490     140702087722128        r9  0x64f4b8           6616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7c1f53490
0x5ffe88:    0x00007ff7c1bc10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7c1cd80c0    0x00000000005ffedc
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff7c1bc1451` and is now `0x7ff7c1bc1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 95, line 51: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1453 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1f535d0     140702087722448        r8  0x652e20           6630944              * rip    0x7ff7c1bc1455     <main+5>
  rbx 0x7ff7c1f53490     140702087722128        r9  0x64f4b8           6616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7c1cd80c0
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 6611808 (in hex `0x64e360`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff7c1bc1453` and is now `0x7ff7c1bc1455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `60 e3 64 00 00 00 00 00`. As a number that is 6611808 (in hex `0x64e360`).

#### Step 4 of 95, line 52: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1455 <main+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1f535d0     140702087722448        r8  0x652e20           6630944              * rip    0x7ff7c1bc1459     <main+9>
  rbx 0x7ff7c1f53490     140702087722128        r9  0x64f4b8           6616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `rsp` held 6291056 (in hex `0x5ffe70`). The processor calculates 6291056 − 32 = 6291024 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe50`. `rip` was `0x7ff7c1bc1455` and is now `0x7ff7c1bc1459`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 95, line 53: `lea rbx, [Numbers]`

*begin with the first packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1459 <main+9>:    lea    rbx,[rip+0x119ba0]        # 0x7ff7c1cdb000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1f535d0     140702087722448        r8  0x652e20           6630944              * rip    0x7ff7c1bc1460     <main+16>
* rbx 0x7ff7c1cdb000     140702085132288        r9  0x64f4b8           6616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb000` goes into `rbx`. This is the address of `Numbers`.
- **Registers:**  `rbx` was `0x7ff7c1f53490` and is now `0x7ff7c1cdb000`. `rip` was `0x7ff7c1bc1459` and is now `0x7ff7c1bc1460`. The instruction is 7 bytes long (`48 8d 1d a0 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 95, line 54: `movzx r12d, word [rbx]`

*load its number*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1460 <main+16>:    movzx  r12d,WORD PTR [rbx]
(gdb) x/2xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1f535d0     140702087722448        r8  0x652e20           6630944              * rip    0x7ff7c1bc1464     <main+20>
  rbx 0x7ff7c1cdb000     140702085132288        r9  0x64f4b8           6616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/2xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7c1cdb000`. That is the address: `0x7ff7c1cdb000`. That is the place that we call `Numbers`. It takes the small number `0xfffd` (with a sign that is -3) from the memory at `[rbx]` (2 bytes) and puts it into the larger `r12d` (4 bytes). The new upper bits are filled with 0. The result is 65533 (in hex `0xfffd`).
- **Registers:**  `r12` was `0x1` and is now `0xfffd`. `rip` was `0x7ff7c1bc1460` and is now `0x7ff7c1bc1464`. The instruction is 4 bytes long (`44 0f b7 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c1cdb000` (`Numbers`): `fd ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xfffd` (with a sign that is -3).

#### Step 7 of 95, line 55: `dec r12d`

*the one before was the last one*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1464 <main+20>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1f535d0     140702087722448        r8  0x652e20           6630944              * rip    0x7ff7c1bc1467     <main.main_Next>
  rbx 0x7ff7c1cdb000     140702085132288        r9  0x64f4b8           6616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0xfffc             65532                  ds     0x2b               43
  rdi 0x3e               62                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `r12d` held 65533 (in hex `0xfffd`). `dec` subtracts 1, and now it holds 65532 (in hex `0xfffc`).
- **Registers:**  `r12` was `0xfffd` and is now `0xfffc`. `rip` was `0x7ff7c1bc1464` and is now `0x7ff7c1bc1467`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 95, line 57: `movzx r13d, word [rbx]`

*load the number of the packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1467 <main.main_Next>:    movzx  r13d,WORD PTR [rbx]
(gdb) x/2xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1f535d0     140702087722448        r8  0x652e20           6630944              * rip    0x7ff7c1bc146b     <main.main_Next+4>
  rbx 0x7ff7c1cdb000     140702085132288        r9  0x64f4b8           6616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffc             65532                  ds     0x2b               43
  rdi 0x3e               62                   * r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/2xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7c1cdb000`. That is the address: `0x7ff7c1cdb000`. That is the place that we call `Numbers`. It takes the small number `0xfffd` (with a sign that is -3) from the memory at `[rbx]` (2 bytes) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is 65533 (in hex `0xfffd`).
- **Registers:**  `r13` was `0x64e360` and is now `0xfffd`. `rip` was `0x7ff7c1bc1467` and is now `0x7ff7c1bc146b`. The instruction is 4 bytes long (`44 0f b7 2b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c1cdb000` (`Numbers`): `fd ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xfffd` (with a sign that is -3).

#### Step 9 of 95, line 58: `mov eax, r13d`

*copy it*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc146b <main.main_Next+4>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0xfffd             65533                  r8  0x652e20           6630944              * rip    0x7ff7c1bc146e     <main.main_Next+7>
  rbx 0x7ff7c1cdb000     140702085132288        r9  0x64f4b8           6616248                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffc             65532                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is 65533 (in hex `0xfffd`). Before, `eax` held `0xc1f535d0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7c1f535d0` and is now `0xfffd`. `rip` was `0x7ff7c1bc146b` and is now `0x7ff7c1bc146e`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 95, line 59: `sub eax, r12d`

*how far is it from the newest?*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc146e <main.main_Next+7>:    sub    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x652e20           6630944              * rip    0x7ff7c1bc1471     <main.main_Next+10>
  rbx 0x7ff7c1cdb000     140702085132288        r9  0x64f4b8           6616248              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffc             65532                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `eax` held 65533 (in hex `0xfffd`). `r12d` holds 65532 (in hex `0xfffc`). The processor calculates 65533 − 65532 = 1 and puts the result into `eax`.
- **Registers:**  `rax` was `0xfffd` and is now `0x1`. `rip` was `0x7ff7c1bc146e` and is now `0x7ff7c1bc1471`. The instruction is 3 bytes long (`44 29 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 95, line 60: `cmp ax, 0`

*only 16 bits, with a sign*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1471 <main.main_Next+10>:    cmp    ax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x652e20           6630944              * rip    0x7ff7c1bc1475     <main.main_Next+14>
  rbx 0x7ff7c1cdb000     140702085132288        r9  0x64f4b8           6616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffc             65532                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `ax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c1bc1471` and is now `0x7ff7c1bc1475`. The instruction is 4 bytes long (`66 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 95, line 61: `jle .main_Late`

*branch if it is not newer*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1475 <main.main_Next+14>:    jle    0x7ff7c1bc1483 <main.main_Late>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x652e20           6630944              * rip    0x7ff7c1bc1477     <main.main_Next+16>
  rbx 0x7ff7c1cdb000     140702085132288        r9  0x64f4b8           6616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffc             65532                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7c1bc1475` and is now `0x7ff7c1bc1477`. The instruction is 2 bytes long (`7e 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 95, line 62: `mov r12d, r13d`

*it is the newest one now*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1477 <main.main_Next+16>:    mov    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x652e20           6630944              * rip    0x7ff7c1bc147a     <main.main_Next+19>
  rbx 0x7ff7c1cdb000     140702085132288        r9  0x64f4b8           6616248                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r12d`. The number is 65533 (in hex `0xfffd`). Before, `r12d` held 65532 (in hex `0xfffc`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xfffc` and is now `0xfffd`. `rip` was `0x7ff7c1bc1477` and is now `0x7ff7c1bc147a`. The instruction is 3 bytes long (`45 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 95, line 63: `lea rcx, [Form_New]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc147a <main.main_Next+19>:    lea    rcx,[rip+0x119b8b]        # 0x7ff7c1cdb00c <Numbers_End>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x652e20           6630944              * rip    0x7ff7c1bc1481     <main.main_Next+26>
  rbx 0x7ff7c1cdb000     140702085132288        r9  0x64f4b8           6616248                eflags 0x202              [ IF ]
* rcx 0x7ff7c1cdb00c     140702085132300        r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb00c` goes into `rcx`. This is the address of `Form_New`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7c1cdb00c`. `rip` was `0x7ff7c1bc147a` and is now `0x7ff7c1bc1481`. The instruction is 7 bytes long (`48 8d 0d 8b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 95, line 64: `jmp .main_Show`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1481 <main.main_Next+26>:    jmp    0x7ff7c1bc148a <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x652e20           6630944              * rip    0x7ff7c1bc148a     <main.main_Show>
  rbx 0x7ff7c1cdb000     140702085132288        r9  0x64f4b8           6616248                eflags 0x202              [ IF ]
  rcx 0x7ff7c1cdb00c     140702085132300        r10 0x956df118f057     164299428917335        cs     0x33               51
  rdx 0x64e360           6611808                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7c1bc1481` and is now `0x7ff7c1bc148a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 95, line 68: `mov edx, r13d`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc148a <main.main_Show>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x652e20           6630944              * rip    0x7ff7c1bc148d     <main.main_Show+3>
  rbx 0x7ff7c1cdb000     140702085132288        r9  0x64f4b8           6616248                eflags 0x202              [ IF ]
  rcx 0x7ff7c1cdb00c     140702085132300        r10 0x956df118f057     164299428917335        cs     0x33               51
* rdx 0xfffd             65533                  r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is 65533 (in hex `0xfffd`). Before, `edx` held `0x64e360`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x64e360` and is now `0xfffd`. `rip` was `0x7ff7c1bc148a` and is now `0x7ff7c1bc148d`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 95, line 69: `call printf`

*write the line*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc148d <main.main_Show+3>:    call   0x7ff7c1cd9b90 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1492     <main.main_Show+8>
  rbx 0x7ff7c1cdb000     140702085132288      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0xd`. `rcx` was `0x7ff7c1cdb00c` and is now `0x5ffda0`. `rdx` was `0xfffd` and is now `0x10000`. `r8` was `0x652e20` and is now `0x7ffffffffffffffc`. `r9` was `0x64f4b8` and is now `0x2042`. `r10` was `0x956df118f057` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff7c1bc148d` and is now `0x7ff7c1bc1492`. The instruction is 5 bytes long (`e8 fe 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 95, line 70: `add rbx, 2`

*go to the next packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1492 <main.main_Show+8>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1496     <main.main_Show+12>
* rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7c1cdb000`. The processor calculates 0x7ff7c1cdb000 + 2 = 0x7ff7c1cdb002 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7c1cdb000` and is now `0x7ff7c1cdb002`. `rip` was `0x7ff7c1bc1492` and is now `0x7ff7c1bc1496`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 95, line 71: `lea rax, [Numbers_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1496 <main.main_Show+12>:    lea    rax,[rip+0x119b6f]        # 0x7ff7c1cdb00c <Numbers_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc149d     <main.main_Show+19>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb00c` goes into `rax`. This is the address of `Form_New`.
- **Registers:**  `rax` was `0xd` and is now `0x7ff7c1cdb00c`. `rip` was `0x7ff7c1bc1496` and is now `0x7ff7c1bc149d`. The instruction is 7 bytes long (`48 8d 05 6f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 95, line 72: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc149d <main.main_Show+19>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc14a0     <main.main_Show+22>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7c1cdb002`, with `rax`, which holds `0x7ff7c1cdb00c`. Secretly it subtracts: 0x7ff7c1cdb002 − 0x7ff7c1cdb00c = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c1bc149d` and is now `0x7ff7c1bc14a0`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 95, line 73: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc14a0 <main.main_Show+22>:    jb     0x7ff7c1bc1467 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1467     <main.main_Next>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffd             65533                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7c1bc14a0` and is now `0x7ff7c1bc1467`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 95, line 57: `movzx r13d, word [rbx]`

*load the number of the packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1467 <main.main_Next>:    movzx  r13d,WORD PTR [rbx]
(gdb) x/2xb 0x7ff7c1cdb002
0x7ff7c1cdb002 <__data_start__+2>:    0xfe    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc146b     <main.main_Next+4>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                   * r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/2xb 0x7ff7c1cdb002
0x7ff7c1cdb002 <__data_start__+2>:    0xfe    0xff
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7c1cdb002`. That is the address: `0x7ff7c1cdb002`. That is the place that we call `Numbers+2`. It takes the small number `0xfffe` (with a sign that is -2) from the memory at `[rbx]` (2 bytes) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is 65534 (in hex `0xfffe`).
- **Registers:**  `r13` was `0xfffd` and is now `0xfffe`. `rip` was `0x7ff7c1bc1467` and is now `0x7ff7c1bc146b`. The instruction is 4 bytes long (`44 0f b7 2b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c1cdb002` (`Numbers+2`): `fe ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xfffe` (with a sign that is -2).

#### Step 23 of 95, line 58: `mov eax, r13d`

*copy it*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc146b <main.main_Next+4>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0xfffe             65534                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc146e     <main.main_Next+7>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is 65534 (in hex `0xfffe`). Before, `eax` held `0xc1cdb00c`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7c1cdb00c` and is now `0xfffe`. `rip` was `0x7ff7c1bc146b` and is now `0x7ff7c1bc146e`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 95, line 59: `sub eax, r12d`

*how far is it from the newest?*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc146e <main.main_Next+7>:    sub    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1471     <main.main_Next+10>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `eax` held 65534 (in hex `0xfffe`). `r12d` holds 65533 (in hex `0xfffd`). The processor calculates 65534 − 65533 = 1 and puts the result into `eax`.
- **Registers:**  `rax` was `0xfffe` and is now `0x1`. `rip` was `0x7ff7c1bc146e` and is now `0x7ff7c1bc1471`. The instruction is 3 bytes long (`44 29 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 95, line 60: `cmp ax, 0`

*only 16 bits, with a sign*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1471 <main.main_Next+10>:    cmp    ax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1475     <main.main_Next+14>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `ax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c1bc1471` and is now `0x7ff7c1bc1475`. The instruction is 4 bytes long (`66 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 95, line 61: `jle .main_Late`

*branch if it is not newer*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1475 <main.main_Next+14>:    jle    0x7ff7c1bc1483 <main.main_Late>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1477     <main.main_Next+16>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffd             65533                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7c1bc1475` and is now `0x7ff7c1bc1477`. The instruction is 2 bytes long (`7e 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 95, line 62: `mov r12d, r13d`

*it is the newest one now*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1477 <main.main_Next+16>:    mov    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc147a     <main.main_Next+19>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r12d`. The number is 65534 (in hex `0xfffe`). Before, `r12d` held 65533 (in hex `0xfffd`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xfffd` and is now `0xfffe`. `rip` was `0x7ff7c1bc1477` and is now `0x7ff7c1bc147a`. The instruction is 3 bytes long (`45 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 95, line 63: `lea rcx, [Form_New]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc147a <main.main_Next+19>:    lea    rcx,[rip+0x119b8b]        # 0x7ff7c1cdb00c <Numbers_End>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1481     <main.main_Next+26>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7c1cdb00c     140702085132300        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb00c` goes into `rcx`. This is the address of `Form_New`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7c1cdb00c`. `rip` was `0x7ff7c1bc147a` and is now `0x7ff7c1bc1481`. The instruction is 7 bytes long (`48 8d 0d 8b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 95, line 64: `jmp .main_Show`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1481 <main.main_Next+26>:    jmp    0x7ff7c1bc148a <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc148a     <main.main_Show>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7c1cdb00c     140702085132300        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7c1bc1481` and is now `0x7ff7c1bc148a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 95, line 68: `mov edx, r13d`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc148a <main.main_Show>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc148d     <main.main_Show+3>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7c1cdb00c     140702085132300        r10 0x1                1                      cs     0x33               51
* rdx 0xfffe             65534                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffd
0x5ffe60:    0x0000000000652e20    0x000000000064f4b8
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is 65534 (in hex `0xfffe`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xfffe`. `rip` was `0x7ff7c1bc148a` and is now `0x7ff7c1bc148d`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 95, line 69: `call printf`

*write the line*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc148d <main.main_Show+3>:    call   0x7ff7c1cd9b90 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1492     <main.main_Show+8>
  rbx 0x7ff7c1cdb002     140702085132290        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6b           6290027                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0xd`. `rcx` was `0x7ff7c1cdb00c` and is now `0x5ffda0`. `rdx` was `0xfffe` and is now `0x10000`. `r10` was `0x1` and is now `0x5ffa6b`. `rip` was `0x7ff7c1bc148d` and is now `0x7ff7c1bc1492`. The instruction is 5 bytes long (`e8 fe 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 95, line 70: `add rbx, 2`

*go to the next packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1492 <main.main_Show+8>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1496     <main.main_Show+12>
* rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7c1cdb002`. The processor calculates 0x7ff7c1cdb002 + 2 = 0x7ff7c1cdb004 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7c1cdb002` and is now `0x7ff7c1cdb004`. `rip` was `0x7ff7c1bc1492` and is now `0x7ff7c1bc1496`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 95, line 71: `lea rax, [Numbers_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1496 <main.main_Show+12>:    lea    rax,[rip+0x119b6f]        # 0x7ff7c1cdb00c <Numbers_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc149d     <main.main_Show+19>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb00c` goes into `rax`. This is the address of `Form_New`.
- **Registers:**  `rax` was `0xd` and is now `0x7ff7c1cdb00c`. `rip` was `0x7ff7c1bc1496` and is now `0x7ff7c1bc149d`. The instruction is 7 bytes long (`48 8d 05 6f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 95, line 72: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc149d <main.main_Show+19>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc14a0     <main.main_Show+22>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7c1cdb004`, with `rax`, which holds `0x7ff7c1cdb00c`. Secretly it subtracts: 0x7ff7c1cdb004 − 0x7ff7c1cdb00c = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c1bc149d` and is now `0x7ff7c1bc14a0`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 95, line 73: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc14a0 <main.main_Show+22>:    jb     0x7ff7c1bc1467 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1467     <main.main_Next>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xfffe             65534                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7c1bc14a0` and is now `0x7ff7c1bc1467`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 95, line 57: `movzx r13d, word [rbx]`

*load the number of the packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1467 <main.main_Next>:    movzx  r13d,WORD PTR [rbx]
(gdb) x/2xb 0x7ff7c1cdb004
0x7ff7c1cdb004 <__data_start__+4>:    0xff    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc146b     <main.main_Next+4>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                   * r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/2xb 0x7ff7c1cdb004
0x7ff7c1cdb004 <__data_start__+4>:    0xff    0xff
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7c1cdb004`. That is the address: `0x7ff7c1cdb004`. That is the place that we call `Numbers+4`. It takes the small number `0xffff` (with a sign that is -1) from the memory at `[rbx]` (2 bytes) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is 65535 (in hex `0xffff`).
- **Registers:**  `r13` was `0xfffe` and is now `0xffff`. `rip` was `0x7ff7c1bc1467` and is now `0x7ff7c1bc146b`. The instruction is 4 bytes long (`44 0f b7 2b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c1cdb004` (`Numbers+4`): `ff ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xffff` (with a sign that is -1).

#### Step 37 of 95, line 58: `mov eax, r13d`

*copy it*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc146b <main.main_Next+4>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0xffff             65535                  r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc146e     <main.main_Next+7>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is 65535 (in hex `0xffff`). Before, `eax` held `0xc1cdb00c`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7c1cdb00c` and is now `0xffff`. `rip` was `0x7ff7c1bc146b` and is now `0x7ff7c1bc146e`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 95, line 59: `sub eax, r12d`

*how far is it from the newest?*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc146e <main.main_Next+7>:    sub    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1471     <main.main_Next+10>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `eax` held 65535 (in hex `0xffff`). `r12d` holds 65534 (in hex `0xfffe`). The processor calculates 65535 − 65534 = 1 and puts the result into `eax`.
- **Registers:**  `rax` was `0xffff` and is now `0x1`. `rip` was `0x7ff7c1bc146e` and is now `0x7ff7c1bc1471`. The instruction is 3 bytes long (`44 29 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 95, line 60: `cmp ax, 0`

*only 16 bits, with a sign*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1471 <main.main_Next+10>:    cmp    ax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1475     <main.main_Next+14>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `ax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c1bc1471` and is now `0x7ff7c1bc1475`. The instruction is 4 bytes long (`66 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 95, line 61: `jle .main_Late`

*branch if it is not newer*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1475 <main.main_Next+14>:    jle    0x7ff7c1bc1483 <main.main_Late>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1477     <main.main_Next+16>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xfffe             65534                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7c1bc1475` and is now `0x7ff7c1bc1477`. The instruction is 2 bytes long (`7e 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 95, line 62: `mov r12d, r13d`

*it is the newest one now*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1477 <main.main_Next+16>:    mov    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc147a     <main.main_Next+19>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r12d`. The number is 65535 (in hex `0xffff`). Before, `r12d` held 65534 (in hex `0xfffe`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xfffe` and is now `0xffff`. `rip` was `0x7ff7c1bc1477` and is now `0x7ff7c1bc147a`. The instruction is 3 bytes long (`45 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 95, line 63: `lea rcx, [Form_New]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc147a <main.main_Next+19>:    lea    rcx,[rip+0x119b8b]        # 0x7ff7c1cdb00c <Numbers_End>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1481     <main.main_Next+26>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7c1cdb00c     140702085132300        r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb00c` goes into `rcx`. This is the address of `Form_New`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7c1cdb00c`. `rip` was `0x7ff7c1bc147a` and is now `0x7ff7c1bc1481`. The instruction is 7 bytes long (`48 8d 0d 8b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 95, line 64: `jmp .main_Show`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1481 <main.main_Next+26>:    jmp    0x7ff7c1bc148a <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc148a     <main.main_Show>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7c1cdb00c     140702085132300        r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7c1bc1481` and is now `0x7ff7c1bc148a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 95, line 68: `mov edx, r13d`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc148a <main.main_Show>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc148d     <main.main_Show+3>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7c1cdb00c     140702085132300        r10 0x5ffa6b           6290027                cs     0x33               51
* rdx 0xffff             65535                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000fffe
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is 65535 (in hex `0xffff`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xffff`. `rip` was `0x7ff7c1bc148a` and is now `0x7ff7c1bc148d`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 95, line 69: `call printf`

*write the line*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc148d <main.main_Show+3>:    call   0x7ff7c1cd9b90 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1492     <main.main_Show+8>
  rbx 0x7ff7c1cdb004     140702085132292        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0xd`. `rcx` was `0x7ff7c1cdb00c` and is now `0x5ffda0`. `rdx` was `0xffff` and is now `0x10000`. `rip` was `0x7ff7c1bc148d` and is now `0x7ff7c1bc1492`. The instruction is 5 bytes long (`e8 fe 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 95, line 70: `add rbx, 2`

*go to the next packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1492 <main.main_Show+8>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1496     <main.main_Show+12>
* rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7c1cdb004`. The processor calculates 0x7ff7c1cdb004 + 2 = 0x7ff7c1cdb006 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7c1cdb004` and is now `0x7ff7c1cdb006`. `rip` was `0x7ff7c1bc1492` and is now `0x7ff7c1bc1496`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 95, line 71: `lea rax, [Numbers_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1496 <main.main_Show+12>:    lea    rax,[rip+0x119b6f]        # 0x7ff7c1cdb00c <Numbers_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc149d     <main.main_Show+19>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb00c` goes into `rax`. This is the address of `Form_New`.
- **Registers:**  `rax` was `0xd` and is now `0x7ff7c1cdb00c`. `rip` was `0x7ff7c1bc1496` and is now `0x7ff7c1bc149d`. The instruction is 7 bytes long (`48 8d 05 6f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 95, line 72: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc149d <main.main_Show+19>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc14a0     <main.main_Show+22>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7c1cdb006`, with `rax`, which holds `0x7ff7c1cdb00c`. Secretly it subtracts: 0x7ff7c1cdb006 − 0x7ff7c1cdb00c = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c1bc149d` and is now `0x7ff7c1bc14a0`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 95, line 73: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc14a0 <main.main_Show+22>:    jb     0x7ff7c1bc1467 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1467     <main.main_Next>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0xffff             65535                  es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7c1bc14a0` and is now `0x7ff7c1bc1467`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 95, line 57: `movzx r13d, word [rbx]`

*load the number of the packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1467 <main.main_Next>:    movzx  r13d,WORD PTR [rbx]
(gdb) x/2xb 0x7ff7c1cdb006
0x7ff7c1cdb006 <__data_start__+6>:    0x01    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc146b     <main.main_Next+4>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                   * r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/2xb 0x7ff7c1cdb006
0x7ff7c1cdb006 <__data_start__+6>:    0x01    0x00
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7c1cdb006`. That is the address: `0x7ff7c1cdb006`. That is the place that we call `Numbers+6`. It takes the small number `1` from the memory at `[rbx]` (2 bytes) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `r13` was `0xffff` and is now `0x1`. `rip` was `0x7ff7c1bc1467` and is now `0x7ff7c1bc146b`. The instruction is 4 bytes long (`44 0f b7 2b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c1cdb006` (`Numbers+6`): `01 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 51 of 95, line 58: `mov eax, r13d`

*copy it*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc146b <main.main_Next+4>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc146e     <main.main_Next+7>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is `1`. Before, `eax` held `0xc1cdb00c`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7c1cdb00c` and is now `0x1`. `rip` was `0x7ff7c1bc146b` and is now `0x7ff7c1bc146e`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 95, line 59: `sub eax, r12d`

*how far is it from the newest?*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc146e <main.main_Next+7>:    sub    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0xffff0002         4294901762             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1471     <main.main_Next+10>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `eax` held `1`. `r12d` holds 65535 (in hex `0xffff`). The processor calculates 1 − 65535 = -65534 and puts the result into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0xffff0002`. `rip` was `0x7ff7c1bc146e` and is now `0x7ff7c1bc1471`. The instruction is 3 bytes long (`44 29 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 95, line 60: `cmp ax, 0`

*only 16 bits, with a sign*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1471 <main.main_Next+10>:    cmp    ax,0x0
(gdb) stepi
(gdb) info registers
  rax 0xffff0002         4294901762             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1475     <main.main_Next+14>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `ax`, which holds `2`, with the number `0`. Secretly it subtracts: 2 − 0 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c1bc1471` and is now `0x7ff7c1bc1475`. The instruction is 4 bytes long (`66 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 95, line 61: `jle .main_Late`

*branch if it is not newer*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1475 <main.main_Next+14>:    jle    0x7ff7c1bc1483 <main.main_Late>
(gdb) stepi
(gdb) info registers
  rax 0xffff0002         4294901762             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1477     <main.main_Next+16>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0xffff             65535                  ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7c1bc1475` and is now `0x7ff7c1bc1477`. The instruction is 2 bytes long (`7e 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 95, line 62: `mov r12d, r13d`

*it is the newest one now*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1477 <main.main_Next+16>:    mov    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0xffff0002         4294901762             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc147a     <main.main_Next+19>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r12d`. The number is `1`. Before, `r12d` held 65535 (in hex `0xffff`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xffff` and is now `0x1`. `rip` was `0x7ff7c1bc1477` and is now `0x7ff7c1bc147a`. The instruction is 3 bytes long (`45 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 95, line 63: `lea rcx, [Form_New]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc147a <main.main_Next+19>:    lea    rcx,[rip+0x119b8b]        # 0x7ff7c1cdb00c <Numbers_End>
(gdb) stepi
(gdb) info registers
  rax 0xffff0002         4294901762             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1481     <main.main_Next+26>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7c1cdb00c     140702085132300        r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb00c` goes into `rcx`. This is the address of `Form_New`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7c1cdb00c`. `rip` was `0x7ff7c1bc147a` and is now `0x7ff7c1bc1481`. The instruction is 7 bytes long (`48 8d 0d 8b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 95, line 64: `jmp .main_Show`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1481 <main.main_Next+26>:    jmp    0x7ff7c1bc148a <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0xffff0002         4294901762             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc148a     <main.main_Show>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7c1cdb00c     140702085132300        r10 0x5ffa6b           6290027                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7c1bc1481` and is now `0x7ff7c1bc148a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 95, line 68: `mov edx, r13d`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc148a <main.main_Show>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0xffff0002         4294901762             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc148d     <main.main_Show+3>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7c1cdb00c     140702085132300        r10 0x5ffa6b           6290027                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x000000000000ffff
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff7c1bc148a` and is now `0x7ff7c1bc148d`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 95, line 69: `call printf`

*write the line*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc148d <main.main_Show+3>:    call   0x7ff7c1cd9b90 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1492     <main.main_Show+8>
  rbx 0x7ff7c1cdb006     140702085132294        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xffff0002` and is now `0xd`. `rcx` was `0x7ff7c1cdb00c` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `r10` was `0x5ffa6b` and is now `0x5ffa6f`. `rip` was `0x7ff7c1bc148d` and is now `0x7ff7c1bc1492`. The instruction is 5 bytes long (`e8 fe 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 95, line 70: `add rbx, 2`

*go to the next packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1492 <main.main_Show+8>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1496     <main.main_Show+12>
* rbx 0x7ff7c1cdb008     140702085132296        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7c1cdb006`. The processor calculates 0x7ff7c1cdb006 + 2 = 0x7ff7c1cdb008 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7c1cdb006` and is now `0x7ff7c1cdb008`. `rip` was `0x7ff7c1bc1492` and is now `0x7ff7c1bc1496`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 95, line 71: `lea rax, [Numbers_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1496 <main.main_Show+12>:    lea    rax,[rip+0x119b6f]        # 0x7ff7c1cdb00c <Numbers_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc149d     <main.main_Show+19>
  rbx 0x7ff7c1cdb008     140702085132296        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb00c` goes into `rax`. This is the address of `Form_New`.
- **Registers:**  `rax` was `0xd` and is now `0x7ff7c1cdb00c`. `rip` was `0x7ff7c1bc1496` and is now `0x7ff7c1bc149d`. The instruction is 7 bytes long (`48 8d 05 6f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 95, line 72: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc149d <main.main_Show+19>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc14a0     <main.main_Show+22>
  rbx 0x7ff7c1cdb008     140702085132296        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7c1cdb008`, with `rax`, which holds `0x7ff7c1cdb00c`. Secretly it subtracts: 0x7ff7c1cdb008 − 0x7ff7c1cdb00c = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c1bc149d` and is now `0x7ff7c1bc14a0`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 95, line 73: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc14a0 <main.main_Show+22>:    jb     0x7ff7c1bc1467 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1467     <main.main_Next>
  rbx 0x7ff7c1cdb008     140702085132296        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7c1bc14a0` and is now `0x7ff7c1bc1467`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 95, line 57: `movzx r13d, word [rbx]`

*load the number of the packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1467 <main.main_Next>:    movzx  r13d,WORD PTR [rbx]
(gdb) x/2xb 0x7ff7c1cdb008
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc146b     <main.main_Next+4>
  rbx 0x7ff7c1cdb008     140702085132296        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/2xb 0x7ff7c1cdb008
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7c1cdb008`. That is the address: `0x7ff7c1cdb008`. That is the place that we call `Numbers+8`. It takes the small number `0` from the memory at `[rbx]` (2 bytes) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x7ff7c1bc1467` and is now `0x7ff7c1bc146b`. The instruction is 4 bytes long (`44 0f b7 2b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c1cdb008` (`Numbers+8`): `00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 65 of 95, line 58: `mov eax, r13d`

*copy it*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc146b <main.main_Next+4>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc146e     <main.main_Next+7>
  rbx 0x7ff7c1cdb008     140702085132296        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is `0`. Before, `eax` held `0xc1cdb00c`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7c1cdb00c` and is now `0x0`. `rip` was `0x7ff7c1bc146b` and is now `0x7ff7c1bc146e`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 95, line 59: `sub eax, r12d`

*how far is it from the newest?*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc146e <main.main_Next+7>:    sub    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1471     <main.main_Next+10>
  rbx 0x7ff7c1cdb008     140702085132296        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `eax` held `0`. `r12d` holds `1`. The processor calculates 0 − 1 = -1 and puts the result into `eax`.
- **Registers:**  `rax` was `0x0` and is now `0xffffffff`. `rip` was `0x7ff7c1bc146e` and is now `0x7ff7c1bc1471`. The instruction is 3 bytes long (`44 29 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 95, line 60: `cmp ax, 0`

*only 16 bits, with a sign*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1471 <main.main_Next+10>:    cmp    ax,0x0
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1475     <main.main_Next+14>
  rbx 0x7ff7c1cdb008     140702085132296        r9  0x2042             8258                 * eflags 0x286              [ PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `ax`, which holds `0xffff` (with a sign that is -1), with the number `0`. Secretly it subtracts: -1 − 0 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c1bc1471` and is now `0x7ff7c1bc1475`. The instruction is 4 bytes long (`66 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 95, line 61: `jle .main_Late`

*branch if it is not newer*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1475 <main.main_Next+14>:    jle    0x7ff7c1bc1483 <main.main_Late>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1483     <main.main_Late>
  rbx 0x7ff7c1cdb008     140702085132296        r9  0x2042             8258                   eflags 0x286              [ PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Late`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7c1bc1475` and is now `0x7ff7c1bc1483`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 95, line 66: `lea rcx, [Form_Old]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1483 <main.main_Late>:    lea    rcx,[rip+0x119b8e]        # 0x7ff7c1cdb018 <Form_Old>
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc148a     <main.main_Show>
  rbx 0x7ff7c1cdb008     140702085132296        r9  0x2042             8258                   eflags 0x286              [ PF SF IF ]
* rcx 0x7ff7c1cdb018     140702085132312        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb018` goes into `rcx`. This is the address of `Form_Old`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7c1cdb018`. `rip` was `0x7ff7c1bc1483` and is now `0x7ff7c1bc148a`. The instruction is 7 bytes long (`48 8d 0d 8e 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 95, line 68: `mov edx, r13d`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc148a <main.main_Show>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0xffffffff         4294967295             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc148d     <main.main_Show+3>
  rbx 0x7ff7c1cdb008     140702085132296        r9  0x2042             8258                   eflags 0x286              [ PF SF IF ]
  rcx 0x7ff7c1cdb018     140702085132312        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000001
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is `0`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7c1bc148a` and is now `0x7ff7c1bc148d`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 95, line 69: `call printf`

*write the line*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc148d <main.main_Show+3>:    call   0x7ff7c1cd9b90 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x15               21                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1492     <main.main_Show+8>
  rbx 0x7ff7c1cdb008     140702085132296        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 21 (in hex `0x15`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xffffffff` and is now `0x15`. `rcx` was `0x7ff7c1cdb018` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `rip` was `0x7ff7c1bc148d` and is now `0x7ff7c1bc1492`. The instruction is 5 bytes long (`e8 fe 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 72 of 95, line 70: `add rbx, 2`

*go to the next packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1492 <main.main_Show+8>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x15               21                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1496     <main.main_Show+12>
* rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7c1cdb008`. The processor calculates 0x7ff7c1cdb008 + 2 = 0x7ff7c1cdb00a and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7c1cdb008` and is now `0x7ff7c1cdb00a`. `rip` was `0x7ff7c1bc1492` and is now `0x7ff7c1bc1496`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 95, line 71: `lea rax, [Numbers_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1496 <main.main_Show+12>:    lea    rax,[rip+0x119b6f]        # 0x7ff7c1cdb00c <Numbers_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc149d     <main.main_Show+19>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb00c` goes into `rax`. This is the address of `Form_New`.
- **Registers:**  `rax` was `0x15` and is now `0x7ff7c1cdb00c`. `rip` was `0x7ff7c1bc1496` and is now `0x7ff7c1bc149d`. The instruction is 7 bytes long (`48 8d 05 6f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 95, line 72: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc149d <main.main_Show+19>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc14a0     <main.main_Show+22>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7c1cdb00a`, with `rax`, which holds `0x7ff7c1cdb00c`. Secretly it subtracts: 0x7ff7c1cdb00a − 0x7ff7c1cdb00c = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c1bc149d` and is now `0x7ff7c1bc14a0`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 95, line 73: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc14a0 <main.main_Show+22>:    jb     0x7ff7c1bc1467 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1467     <main.main_Next>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7c1bc14a0` and is now `0x7ff7c1bc1467`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 95, line 57: `movzx r13d, word [rbx]`

*load the number of the packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1467 <main.main_Next>:    movzx  r13d,WORD PTR [rbx]
(gdb) x/2xb 0x7ff7c1cdb00a
0x7ff7c1cdb00a <__data_start__+10>:    0x02    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc146b     <main.main_Next+4>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/2xb 0x7ff7c1cdb00a
0x7ff7c1cdb00a <__data_start__+10>:    0x02    0x00
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7c1cdb00a`. That is the address: `0x7ff7c1cdb00a`. That is the place that we call `Numbers+10`. It takes the small number `2` from the memory at `[rbx]` (2 bytes) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `r13` was `0x0` and is now `0x2`. `rip` was `0x7ff7c1bc1467` and is now `0x7ff7c1bc146b`. The instruction is 4 bytes long (`44 0f b7 2b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7c1cdb00a` (`Numbers+10`): `02 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 77 of 95, line 58: `mov eax, r13d`

*copy it*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc146b <main.main_Next+4>:    mov    eax,r13d
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc146e     <main.main_Next+7>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `eax`. The number is `2`. Before, `eax` held `0xc1cdb00c`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff7c1cdb00c` and is now `0x2`. `rip` was `0x7ff7c1bc146b` and is now `0x7ff7c1bc146e`. The instruction is 3 bytes long (`44 89 e8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 95, line 59: `sub eax, r12d`

*how far is it from the newest?*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc146e <main.main_Next+7>:    sub    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1471     <main.main_Next+10>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `eax` held `2`. `r12d` holds `1`. The processor calculates 2 − 1 = 1 and puts the result into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x1`. `rip` was `0x7ff7c1bc146e` and is now `0x7ff7c1bc1471`. The instruction is 3 bytes long (`44 29 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 95, line 60: `cmp ax, 0`

*only 16 bits, with a sign*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1471 <main.main_Next+10>:    cmp    ax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1475     <main.main_Next+14>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `ax`, which holds `1`, with the number `0`. Secretly it subtracts: 1 − 0 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c1bc1471` and is now `0x7ff7c1bc1475`. The instruction is 4 bytes long (`66 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 95, line 61: `jle .main_Late`

*branch if it is not newer*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1475 <main.main_Next+14>:    jle    0x7ff7c1bc1483 <main.main_Late>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1477     <main.main_Next+16>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7c1bc1475` and is now `0x7ff7c1bc1477`. The instruction is 2 bytes long (`7e 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 95, line 62: `mov r12d, r13d`

*it is the newest one now*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1477 <main.main_Next+16>:    mov    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc147a     <main.main_Next+19>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r12d`. The number is `2`. Before, `r12d` held `1`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x7ff7c1bc1477` and is now `0x7ff7c1bc147a`. The instruction is 3 bytes long (`45 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 95, line 63: `lea rcx, [Form_New]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc147a <main.main_Next+19>:    lea    rcx,[rip+0x119b8b]        # 0x7ff7c1cdb00c <Numbers_End>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1481     <main.main_Next+26>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7c1cdb00c     140702085132300        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb00c` goes into `rcx`. This is the address of `Form_New`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff7c1cdb00c`. `rip` was `0x7ff7c1bc147a` and is now `0x7ff7c1bc1481`. The instruction is 7 bytes long (`48 8d 0d 8b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 95, line 64: `jmp .main_Show`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1481 <main.main_Next+26>:    jmp    0x7ff7c1bc148a <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc148a     <main.main_Show>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7c1cdb00c     140702085132300        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Show`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff7c1bc1481` and is now `0x7ff7c1bc148a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 95, line 68: `mov edx, r13d`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc148a <main.main_Show>:    mov    edx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc148d     <main.main_Show+3>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7c1cdb00c     140702085132300        r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000000
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `edx`. The number is `2`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff7c1bc148a` and is now `0x7ff7c1bc148d`. The instruction is 3 bytes long (`44 89 ea`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 95, line 69: `call printf`

*write the line*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc148d <main.main_Show+3>:    call   0x7ff7c1cd9b90 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1492     <main.main_Show+8>
  rbx 0x7ff7c1cdb00a     140702085132298        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000002
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0xd`. `rcx` was `0x7ff7c1cdb00c` and is now `0x5ffda0`. `rdx` was `0x2` and is now `0x10000`. `rip` was `0x7ff7c1bc148d` and is now `0x7ff7c1bc1492`. The instruction is 5 bytes long (`e8 fe 86 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 86 of 95, line 70: `add rbx, 2`

*go to the next packet*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1492 <main.main_Show+8>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc1496     <main.main_Show+12>
* rbx 0x7ff7c1cdb00c     140702085132300        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000002
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `rbx` held `0x7ff7c1cdb00a`. The processor calculates 0x7ff7c1cdb00a + 2 = 0x7ff7c1cdb00c and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff7c1cdb00a` and is now `0x7ff7c1cdb00c`. `rip` was `0x7ff7c1bc1492` and is now `0x7ff7c1bc1496`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 95, line 71: `lea rax, [Numbers_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc1496 <main.main_Show+12>:    lea    rax,[rip+0x119b6f]        # 0x7ff7c1cdb00c <Numbers_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc149d     <main.main_Show+19>
  rbx 0x7ff7c1cdb00c     140702085132300        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000002
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7c1cdb00c` goes into `rax`. This is the address of `Form_New`.
- **Registers:**  `rax` was `0xd` and is now `0x7ff7c1cdb00c`. `rip` was `0x7ff7c1bc1496` and is now `0x7ff7c1bc149d`. The instruction is 7 bytes long (`48 8d 05 6f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 95, line 72: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc149d <main.main_Show+19>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc14a0     <main.main_Show+22>
  rbx 0x7ff7c1cdb00c     140702085132300        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000002
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff7c1cdb00c`, with `rax`, which holds `0x7ff7c1cdb00c`. Secretly it subtracts: 0x7ff7c1cdb00c − 0x7ff7c1cdb00c = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7c1bc149d` and is now `0x7ff7c1bc14a0`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 95, line 73: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc14a0 <main.main_Show+22>:    jb     0x7ff7c1bc1467 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7c1cdb00c     140702085132300        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc14a2     <main.main_Pop_Regi…
  rbx 0x7ff7c1cdb00c     140702085132300        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000002
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7c1bc14a0` and is now `0x7ff7c1bc14a2`. The instruction is 2 bytes long (`72 c5`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 95, line 75: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc14a2 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc14a4     <main.main_Pop_Regi…
  rbx 0x7ff7c1cdb00c     140702085132300        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7c1f53490    0x0000000000000002
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xc1cdb00c`.
- **Registers:**  `rax` was `0x7ff7c1cdb00c` and is now `0x0`. `rip` was `0x7ff7c1bc14a2` and is now `0x7ff7c1bc14a4`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 95, line 76: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc14a4 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc14a8     <main.main_Pop_Regi…
  rbx 0x7ff7c1cdb00c     140702085132300        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x000000000064e360    0x0000000000000001
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7c1cd80c0
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 32 = 6291056 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe70`. `rip` was `0x7ff7c1bc14a4` and is now `0x7ff7c1bc14a8`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 92 of 95, line 77: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc14a8 <main.main_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc14aa     <main.main_Pop_Regi…
  rbx 0x7ff7c1cdb00c     140702085132300        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff7c1f53490
0x5ffe88:    0x00007ff7c1bc10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7c1cd80c0    0x00000000005ffedc
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 6611808 (in hex `0x64e360`). Then `rsp` becomes 8 larger: `0x5ffe70` becomes `0x5ffe78`.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe78`. `r13` was `0x2` and is now `0x64e360`. `rip` was `0x7ff7c1bc14a8` and is now `0x7ff7c1bc14aa`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe70`. There stood `60 e3 64 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 93 of 95, line 78: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc14aa <main.main_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc14ac     <main.main_Pop_Regi…
  rbx 0x7ff7c1cdb00c     140702085132300        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7c1f53490    0x00007ff7c1bc10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7c1cd80c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x2` and is now `0x1`. `rip` was `0x7ff7c1bc14aa` and is now `0x7ff7c1bc14ac`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 94 of 95, line 79: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc14ac <main.main_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc14ad     <main.main_Pop_Regi…
* rbx 0x7ff7c1f53490     140702087722128        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7c1bc10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7c1cd80c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7c1f53490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x7ff7c1cdb00c` and is now `0x7ff7c1f53490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7c1bc14ac` and is now `0x7ff7c1bc14ad`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 f5 c1 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 95 of 95, line 80: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7c1bc14ad <main.main_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7c1bc10c9     <__tmainCRTStartup+…
  rbx 0x7ff7c1f53490     140702087722128        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x64e360           6611808                es     0x2b               43
  rbp 0x7ff7c1f53498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x64def0           6610672                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7c1cd80c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/44xb 0x7ff7c1cdb000
0x7ff7c1cdb000 <__data_start__>:    0xfd    0xff    0xfe    0xff    0xff    0xff    0x01    0x00
0x7ff7c1cdb008 <__data_start__+8>:    0x00    0x00    0x02    0x00    0x25    0x35    0x64    0x20
0x7ff7c1cdb010 <Numbers_End+4>:    0x69    0x73    0x20    0x6e    0x65    0x77    0x0a    0x00
0x7ff7c1cdb018 <Form_Old>:    0x25    0x35    0x64    0x20    0x63    0x6f    0x6d    0x65
0x7ff7c1cdb020 <Form_Old+8>:    0x73    0x20    0x74    0x6f    0x6f    0x20    0x6c    0x61
0x7ff7c1cdb028 <Form_Old+16>:    0x74    0x65    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7c1bc10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7c1bc14ad` and is now `0x7ff7c1bc10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 bc c1 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `soft.asm`: the source code

```nasm
;
; FILE: soft.asm
;
; DESCRIPTION:
; Solution: a copy follows the places of the host softly.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Places:
  dd        0.0, 60.0, 60.0, 120.0                              ; what the host says
Places_End:
Part:
  dd        0.5                                                 ; part of the way in each picture
Form:
  db        "host %4.0f   copy %6.2f", 10, 0                    ; one line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Copy:
  resd      1                                                   ; place of the copy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a copy to the place that the host sends.
;
; @details The host speaks at every second picture only.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Places]                                       ; begin with the first place
.main_Place:
  mov       r12d, 2                                             ; two pictures for each place
.main_Picture:
  movss     xmm0, [rbx]                                         ; load the goal
  subss     xmm0, [Copy]                                        ; way to it
  mulss     xmm0, [Part]                                        ; only a part of it
  addss     xmm0, [Copy]                                        ; from the old place
  movss     [Copy], xmm0                                        ; the copy is there now
  lea       rcx, [Form]                                         ; load address of the line
  cvtss2sd  xmm1, [rbx]                                         ; printf wants 64 bits
  movq      rdx, xmm1                                           ; the copy for printf
  cvtss2sd  xmm2, [Copy]                                        ; printf wants 64 bits
  movq      r8, xmm2                                            ; the copy for printf
  call      printf                                              ; show the line
  dec       r12d                                                ; one picture less
  jnz       .main_Picture                                       ; repeat
  add       rbx, 4                                              ; go to the next place
  lea       rax, [Places_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Place                                         ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                            | **What it does**                                             |
| -------- | ----------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                       | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`             | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern printf`                     | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`                       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 24       | `section .data`                     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Places:`                           | A name for the memory that follows. In the code, `Places` is the address of its first byte, and `[Places]` is what lies there. |
| 26       | `dd 0.0, 60.0, 60.0, 120.0`         | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 27       | `Places_End:`                       | A name for the memory that follows. In the code, `Places_End` is the address of its first byte, and `[Places_End]` is what lies there. |
| 28       | `Part:`                             | A name for the memory that follows. In the code, `Part` is the address of its first byte, and `[Part]` is what lies there. |
| 29       | `dd 0.5`                            | It writes a number into memory. `dd` means 4 bytes for each number. |
| 30       | `Form:`                             | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 31       | `db "host %4.0f copy %6.2f", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .bss`                      | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 38       | `Copy:`                             | A name for the memory that follows. In the code, `Copy` is the address of its first byte, and `[Copy]` is what lies there. |
| 39       | `resd 1`                            | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 45       | `section .text`                     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `main:`                             | The function `main` begins here. What it does: Moves a copy to the place that the host sends. |
| 56       | `.main_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `push r12`                          | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 59       | `sub rsp, 40`                       | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 60       | `lea rbx, [Places]`                 | It works out the address of `Places` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `.main_Place:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Place`. |
| 62       | `mov r12d, 2`                       | It puts the number 2 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 63       | `.main_Picture:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Picture`. |
| 64       | `movss xmm0, [rbx]`                 | It reads a float (4 bytes) from the memory at the address in `rbx` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 65       | `subss xmm0, [Copy]`                | It subtracts the number in memory at the place that is called `Copy` from `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 66       | `mulss xmm0, [Part]`                | It multiplies `xmm0` by the number in memory at the place that is called `Part`. These are floats. The result stays in `xmm0`. No flag changes. |
| 67       | `addss xmm0, [Copy]`                | It adds the number in memory at the place that is called `Copy` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 68       | `movss [Copy], xmm0`                | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Copy`. No flag changes. |
| 69       | `lea rcx, [Form]`                   | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `cvtss2sd xmm1, [rbx]`              | It makes a double from the float: it takes the number in memory at the address in `rbx` and puts the result into `xmm1`. No flag changes. |
| 71       | `movq rdx, xmm1`                    | It copies 64 bits from `xmm1` into `rdx`, just as they are. Nothing is converted. No flag changes. |
| 72       | `cvtss2sd xmm2, [Copy]`             | It makes a double from the float: it takes the number in memory at the place that is called `Copy` and puts the result into `xmm2`. No flag changes. |
| 73       | `movq r8, xmm2`                     | It copies 64 bits from `xmm2` into `r8`, just as they are. Nothing is converted. No flag changes. |
| 74       | `call printf`                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 75       | `dec r12d`                          | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 76       | `jnz .main_Picture`                 | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Picture`. If no, it simply goes on with the next line. |
| 77       | `add rbx, 4`                        | It adds the number 4 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 78       | `lea rax, [Places_End]`             | It works out the address of `Places_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 79       | `cmp rbx, rax`                      | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 80       | `jb .main_Place`                    | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Place`. If no, it simply goes on with the next line. |
| 81       | `.main_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 82       | `xor eax, eax`                      | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 83       | `add rsp, 40`                       | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 84       | `pop r12`                           | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 85       | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 86       | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `soft` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK097
PS> ..\engine\build.ps1 soft
Built: soft.exe
PS> gdb -q .\soft.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6e9971450 in main ()
(gdb) x/i $rip
=> 0x7ff6e9971450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 97 soft
```

#### Step 1 of 133, line 57: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6e9971450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e9971451     <main+1>
  rbx 0x7ff6e9d03490     140698461418640        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6e9a88100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6e9d03490` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6e9971450` and is now `0x7ff6e9971451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `90 34 d0 e9 f6 7f 00 00`. As a number that is `0x7ff6e9d03490`.

#### Step 2 of 133, line 58: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6e9971451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e9971453     <main+3>
  rbx 0x7ff6e9d03490     140698461418640        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6e9d03490
0x5ffe88:    0x00007ff6e99710c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6e9a88100    0x00000000005ffedc
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff6e9971451` and is now `0x7ff6e9971453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 133, line 59: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6e9971453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e9971457     <main+7>
  rbx 0x7ff6e9d03490     140698461418640        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff6e9971453` and is now `0x7ff6e9971457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 133, line 60: `lea rbx, [Places]`

*begin with the first place*

```text
(gdb) x/i $rip
=> 0x7ff6e9971457 <main+7>:    lea    rbx,[rip+0x119ba2]        # 0x7ff6e9a8b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e997145e     <main.main_Place>
* rbx 0x7ff6e9a8b000     140698458828800        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6e9a8b000` goes into `rbx`. This is the address of `Places`.
- **Registers:**  `rbx` was `0x7ff6e9d03490` and is now `0x7ff6e9a8b000`. `rip` was `0x7ff6e9971457` and is now `0x7ff6e997145e`. The instruction is 7 bytes long (`48 8d 1d a2 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 133, line 62: `mov r12d, 2`

*two pictures for each place*

```text
(gdb) x/i $rip
=> 0x7ff6e997145e <main.main_Place>:    mov    r12d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e9971464     <main.main_Picture>
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It puts the number `2` into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x7ff6e997145e` and is now `0x7ff6e9971464`. The instruction is 6 bytes long (`41 bc 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 133, line 64: `movss xmm0, [rbx]`

*load the goal*

```text
(gdb) x/i $rip
=> 0x7ff6e9971464 <main.main_Picture>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e9971468     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6e9a8b000`. That is the address: `0x7ff6e9a8b000`. That is the place that we call `Places`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6e9971464` and is now `0x7ff6e9971468`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9a8b000` (`Places`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 7 of 133, line 65: `subss xmm0, [Copy]`

*way to it*

```text
(gdb) x/i $rip
=> 0x7ff6e9971468 <main.main_Picture+4>:    subss  xmm0,DWORD PTR [rip+0x16ebc0]        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e9971470     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It calculates with the lowest float of each register: 0 − 0 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6e9971468` and is now `0x7ff6e9971470`. The instruction is 8 bytes long (`f3 0f 5c 05 c0 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9ae0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 8 of 133, line 66: `mulss xmm0, [Part]`

*only a part of it*

```text
(gdb) x/i $rip
=> 0x7ff6e9971470 <main.main_Picture+12>:    mulss  xmm0,DWORD PTR [rip+0x119b98]        # 0x7ff6e9a8b010 <Places_End>
(gdb) x/4xb 0x7ff6e9a8b010
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e9971478     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9a8b010
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9a8b010`. That is the place that we call `Part`. It calculates with the lowest float of each register: 0 × 0.5 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6e9971470` and is now `0x7ff6e9971478`. The instruction is 8 bytes long (`f3 0f 59 05 98 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9a8b010` (`Part`): `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 9 of 133, line 67: `addss xmm0, [Copy]`

*from the old place*

```text
(gdb) x/i $rip
=> 0x7ff6e9971478 <main.main_Picture+20>:    addss  xmm0,DWORD PTR [rip+0x16ebb0]        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e9971480     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It calculates with the lowest float of each register: 0 + 0 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6e9971478` and is now `0x7ff6e9971480`. The instruction is 8 bytes long (`f3 0f 58 05 b0 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9ae0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 10 of 133, line 68: `movss [Copy], xmm0`

*the copy is there now*

```text
(gdb) x/i $rip
=> 0x7ff6e9971480 <main.main_Picture+28>:    movss  DWORD PTR [rip+0x16eba8],xmm0        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e9971488     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Copy]`. The number is 0.
- **Registers:**  `rip` was `0x7ff6e9971480` and is now `0x7ff6e9971488`. The instruction is 8 bytes long (`f3 0f 11 05 a8 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6e9ae0030`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 11 of 133, line 69: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6e9971488 <main.main_Picture+36>:    lea    rcx,[rip+0x119b85]        # 0x7ff6e9a8b014 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e997148f     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
* rcx 0x7ff6e9a8b014     140698458828820        r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6e9a8b014` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6e9a8b014`. `rip` was `0x7ff6e9971488` and is now `0x7ff6e997148f`. The instruction is 7 bytes long (`48 8d 0d 85 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 133, line 70: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6e997148f <main.main_Picture+43>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e9971493     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x7d8a30           8227376                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x505c, 0x6275, 0x696c, 0x5c63}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_float = {0x0, 0x0, 0x6275505c, 0x5c63696c}, v2_double = {0x0, 0x5c63696c6275505c}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x5c, 0x50, 0x75, 0x62, 0x6c, 0x69, 0x63, 0x5c}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_int32 = {0x0, 0x0, 0x6275505c, 0x5c63696c}, v2_int64 = {0x0, 0x5c63696c6275505c}, uint128 = 0x5c63696c6275505c0000000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6e9a8b000`. That is the address: `0x7ff6e9a8b000`. That is the place that we call `Places`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6e997148f` and is now `0x7ff6e9971493`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9a8b000` (`Places`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 13 of 133, line 71: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6e9971493 <main.main_Picture+47>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e9971498     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x505c, 0x6275, 0x696c, 0x5c63}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_float = {0x0, 0x0, 0x6275505c, 0x5c63696c}, v2_double = {0x0, 0x5c63696c6275505c}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x5c, 0x50, 0x75, 0x62, 0x6c, 0x69, 0x63, 0x5c}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_int32 = {0x0, 0x0, 0x6275505c, 0x5c63696c}, v2_int64 = {0x0, 0x5c63696c6275505c}, uint128 = 0x5c63696c6275505c0000000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x7d8a30` and is now `0x0`. `rip` was `0x7ff6e9971493` and is now `0x7ff6e9971498`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 133, line 72: `cvtss2sd xmm2, [Copy]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6e9971498 <main.main_Picture+52>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb90]        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960        r8  0x7de7e0           8251360              * rip    0x7ff6e99714a0     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x63, 0x5c, 0x74, 0x5c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x63, 0x5c, 0x74, 0x5c}, v4_float = {0x0, 0x0, 0x5c0063, 0x5c0074}, v2_double = {0x0, 0x5c0074005c0063}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x63, 0x0, 0x5c, 0x0, 0x74, 0x0, 0x5c, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x63, 0x5c, 0x74, 0x5c}, v4_int32 = {0x0, 0x0, 0x5c0063, 0x5c0074}, v2_int64 = {0x0, 0x5c0074005c0063}, uint128 = 0x5c0074005c00630000000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6e9971498` and is now `0x7ff6e99714a0`. The instruction is 8 bytes long (`f3 0f 5a 15 90 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9ae0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 15 of 133, line 73: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6e99714a0 <main.main_Picture+60>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9d035d0     140698461418960      * r8  0x0                0                    * rip    0x7ff6e99714a5     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x7d9b88           8231816                eflags 0x206              [ PF IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0xf5acc4a5be65     270122382376549        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x63, 0x5c, 0x74, 0x5c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x63, 0x5c, 0x74, 0x5c}, v4_float = {0x0, 0x0, 0x5c0063, 0x5c0074}, v2_double = {0x0, 0x5c0074005c0063}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x63, 0x0, 0x5c, 0x0, 0x74, 0x0, 0x5c, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x63, 0x5c, 0x74, 0x5c}, v4_int32 = {0x0, 0x0, 0x5c0063, 0x5c0074}, v2_int64 = {0x0, 0x5c0074005c0063}, uint128 = 0x5c0074005c00630000000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7de7e0` and is now `0x0`. `rip` was `0x7ff6e99714a0` and is now `0x7ff6e99714a5`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 133, line 74: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6e99714a5 <main.main_Picture+65>:    call   0x7ff6e9a89bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e99714aa     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6e9d035d0` and is now `0x18`. `rcx` was `0x7ff6e9a8b014` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x7d9b88` and is now `0x2042`. `r10` was `0xf5acc4a5be65` and is now `0x5ff870`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff6e99714a5` and is now `0x7ff6e99714aa`. The instruction is 5 bytes long (`e8 26 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 133, line 75: `dec r12d`

*one picture less*

```text
(gdb) x/i $rip
=> 0x7ff6e99714aa <main.main_Picture+70>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e99714ad     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x7ff6e99714aa` and is now `0x7ff6e99714ad`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 133, line 76: `jnz .main_Picture`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff6e99714ad <main.main_Picture+73>:    jne    0x7ff6e9971464 <main.main_Picture>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971464     <main.main_Picture>
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Picture`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6e99714ad` and is now `0x7ff6e9971464`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 133, line 64: `movss xmm0, [rbx]`

*load the goal*

```text
(gdb) x/i $rip
=> 0x7ff6e9971464 <main.main_Picture>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971468     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6e9a8b000`. That is the address: `0x7ff6e9a8b000`. That is the place that we call `Places`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6e9971464` and is now `0x7ff6e9971468`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9a8b000` (`Places`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 20 of 133, line 65: `subss xmm0, [Copy]`

*way to it*

```text
(gdb) x/i $rip
=> 0x7ff6e9971468 <main.main_Picture+4>:    subss  xmm0,DWORD PTR [rip+0x16ebc0]        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971470     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It calculates with the lowest float of each register: 0 − 0 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6e9971468` and is now `0x7ff6e9971470`. The instruction is 8 bytes long (`f3 0f 5c 05 c0 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9ae0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 21 of 133, line 66: `mulss xmm0, [Part]`

*only a part of it*

```text
(gdb) x/i $rip
=> 0x7ff6e9971470 <main.main_Picture+12>:    mulss  xmm0,DWORD PTR [rip+0x119b98]        # 0x7ff6e9a8b010 <Places_End>
(gdb) x/4xb 0x7ff6e9a8b010
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971478     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9a8b010
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9a8b010`. That is the place that we call `Part`. It calculates with the lowest float of each register: 0 × 0.5 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6e9971470` and is now `0x7ff6e9971478`. The instruction is 8 bytes long (`f3 0f 59 05 98 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9a8b010` (`Part`): `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 22 of 133, line 67: `addss xmm0, [Copy]`

*from the old place*

```text
(gdb) x/i $rip
=> 0x7ff6e9971478 <main.main_Picture+20>:    addss  xmm0,DWORD PTR [rip+0x16ebb0]        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971480     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It calculates with the lowest float of each register: 0 + 0 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6e9971478` and is now `0x7ff6e9971480`. The instruction is 8 bytes long (`f3 0f 58 05 b0 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9ae0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 23 of 133, line 68: `movss [Copy], xmm0`

*the copy is there now*

```text
(gdb) x/i $rip
=> 0x7ff6e9971480 <main.main_Picture+28>:    movss  DWORD PTR [rip+0x16eba8],xmm0        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971488     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Copy]`. The number is 0.
- **Registers:**  `rip` was `0x7ff6e9971480` and is now `0x7ff6e9971488`. The instruction is 8 bytes long (`f3 0f 11 05 a8 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6e9ae0030`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 24 of 133, line 69: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6e9971488 <main.main_Picture+36>:    lea    rcx,[rip+0x119b85]        # 0x7ff6e9a8b014 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e997148f     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6e9a8b014` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6e9a8b014`. `rip` was `0x7ff6e9971488` and is now `0x7ff6e997148f`. The instruction is 7 bytes long (`48 8d 0d 85 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 133, line 70: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6e997148f <main.main_Picture+43>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971493     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6e9a8b000`. That is the address: `0x7ff6e9a8b000`. That is the place that we call `Places`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6e997148f` and is now `0x7ff6e9971493`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9a8b000` (`Places`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 26 of 133, line 71: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6e9971493 <main.main_Picture+47>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971498     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff6e9971493` and is now `0x7ff6e9971498`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 133, line 72: `cvtss2sd xmm2, [Copy]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6e9971498 <main.main_Picture+52>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb90]        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e99714a0     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6e9971498` and is now `0x7ff6e99714a0`. The instruction is 8 bytes long (`f3 0f 5a 15 90 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9ae0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 28 of 133, line 73: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6e99714a0 <main.main_Picture+60>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x18               24                   * r8  0x0                0                    * rip    0x7ff6e99714a5     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x00000000007d9b88
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff6e99714a0` and is now `0x7ff6e99714a5`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 133, line 74: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6e99714a5 <main.main_Picture+65>:    call   0x7ff6e9a89bd0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e99714aa     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6e9a8b014` and is now `0x5ffda0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff6e99714a5` and is now `0x7ff6e99714aa`. The instruction is 5 bytes long (`e8 26 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 133, line 75: `dec r12d`

*one picture less*

```text
(gdb) x/i $rip
=> 0x7ff6e99714aa <main.main_Picture+70>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e99714ad     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff6e99714aa` and is now `0x7ff6e99714ad`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 133, line 76: `jnz .main_Picture`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff6e99714ad <main.main_Picture+73>:    jne    0x7ff6e9971464 <main.main_Picture>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e99714af     <main.main_Picture+…
  rbx 0x7ff6e9a8b000     140698458828800        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6e99714ad` and is now `0x7ff6e99714af`. The instruction is 2 bytes long (`75 b5`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 133, line 77: `add rbx, 4`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff6e99714af <main.main_Picture+75>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e99714b3     <main.main_Picture+…
* rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `rbx` held `0x7ff6e9a8b000`. The processor calculates 0x7ff6e9a8b000 + 4 = 0x7ff6e9a8b004 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6e9a8b000` and is now `0x7ff6e9a8b004`. `rip` was `0x7ff6e99714af` and is now `0x7ff6e99714b3`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 133, line 78: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6e99714b3 <main.main_Picture+79>:    lea    rax,[rip+0x119b56]        # 0x7ff6e9a8b010 <Places_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e99714ba     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6e9a8b010` goes into `rax`. This is the address of `Part`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff6e9a8b010`. `rip` was `0x7ff6e99714b3` and is now `0x7ff6e99714ba`. The instruction is 7 bytes long (`48 8d 05 56 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 133, line 79: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6e99714ba <main.main_Picture+86>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e99714bd     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6e9a8b004`, with `rax`, which holds `0x7ff6e9a8b010`. Secretly it subtracts: 0x7ff6e9a8b004 − 0x7ff6e9a8b010 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6e99714ba` and is now `0x7ff6e99714bd`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 133, line 80: `jb .main_Place`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6e99714bd <main.main_Picture+89>:    jb     0x7ff6e997145e <main.main_Place>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e997145e     <main.main_Place>
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Place`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6e99714bd` and is now `0x7ff6e997145e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 133, line 62: `mov r12d, 2`

*two pictures for each place*

```text
(gdb) x/i $rip
=> 0x7ff6e997145e <main.main_Place>:    mov    r12d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971464     <main.main_Picture>
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It puts the number `2` into `r12d`. That fills 4 bytes. Before, `r12d` held `0`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x0` and is now `0x2`. `rip` was `0x7ff6e997145e` and is now `0x7ff6e9971464`. The instruction is 6 bytes long (`41 bc 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 133, line 64: `movss xmm0, [rbx]`

*load the goal*

```text
(gdb) x/i $rip
=> 0x7ff6e9971464 <main.main_Picture>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6e9a8b004
0x7ff6e9a8b004 <__data_start__+4>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971468     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9a8b004
0x7ff6e9a8b004 <__data_start__+4>:    0x00    0x00    0x70    0x42
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6e9a8b004`. That is the address: `0x7ff6e9a8b004`. That is the place that we call `Places+4`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 60. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6e9971464` and is now `0x7ff6e9971468`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9a8b004` (`Places+4`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 38 of 133, line 65: `subss xmm0, [Copy]`

*way to it*

```text
(gdb) x/i $rip
=> 0x7ff6e9971468 <main.main_Picture+4>:    subss  xmm0,DWORD PTR [rip+0x16ebc0]        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971470     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It calculates with the lowest float of each register: 60 − 0 = 60. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6e9971468` and is now `0x7ff6e9971470`. The instruction is 8 bytes long (`f3 0f 5c 05 c0 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9ae0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 39 of 133, line 66: `mulss xmm0, [Part]`

*only a part of it*

```text
(gdb) x/i $rip
=> 0x7ff6e9971470 <main.main_Picture+12>:    mulss  xmm0,DWORD PTR [rip+0x119b98]        # 0x7ff6e9a8b010 <Places_End>
(gdb) x/4xb 0x7ff6e9a8b010
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971478     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9a8b010
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9a8b010`. That is the place that we call `Part`. It calculates with the lowest float of each register: 60 × 0.5 = 30. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6e9971470` and is now `0x7ff6e9971478`. The instruction is 8 bytes long (`f3 0f 59 05 98 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9a8b010` (`Part`): `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 40 of 133, line 67: `addss xmm0, [Copy]`

*from the old place*

```text
(gdb) x/i $rip
=> 0x7ff6e9971478 <main.main_Picture+20>:    addss  xmm0,DWORD PTR [rip+0x16ebb0]        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971480     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It calculates with the lowest float of each register: 30 + 0 = 30. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6e9971478` and is now `0x7ff6e9971480`. The instruction is 8 bytes long (`f3 0f 58 05 b0 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9ae0030`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 41 of 133, line 68: `movss [Copy], xmm0`

*the copy is there now*

```text
(gdb) x/i $rip
=> 0x7ff6e9971480 <main.main_Picture+28>:    movss  DWORD PTR [rip+0x16eba8],xmm0        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971488     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0xf0    0x41
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Copy]`. The number is 30.
- **Registers:**  `rip` was `0x7ff6e9971480` and is now `0x7ff6e9971488`. The instruction is 8 bytes long (`f3 0f 11 05 a8 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6e9ae0030` were `00 00 00 00` and are now `00 00 f0 41`. The lowest byte stands first. As a float that is 30.

#### Step 42 of 133, line 69: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6e9971488 <main.main_Picture+36>:    lea    rcx,[rip+0x119b85]        # 0x7ff6e9a8b014 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e997148f     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
* rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6e9a8b014` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6e9a8b014`. `rip` was `0x7ff6e9971488` and is now `0x7ff6e997148f`. The instruction is 7 bytes long (`48 8d 0d 85 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 133, line 70: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6e997148f <main.main_Picture+43>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6e9a8b004
0x7ff6e9a8b004 <__data_start__+4>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971493     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9a8b004
0x7ff6e9a8b004 <__data_start__+4>:    0x00    0x00    0x70    0x42
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x404e0000, 0x0, 0x0}, v2_double = {0x404e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x4e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x404e0000, 0x0, 0x0}, v2_int64 = {0x404e000000000000, 0x0}, uint128 = 0x404e000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6e9a8b004`. That is the address: `0x7ff6e9a8b004`. That is the place that we call `Places+4`. It makes a double (8 bytes) from the float 60. The result is 60. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6e997148f` and is now `0x7ff6e9971493`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9a8b004` (`Places+4`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 44 of 133, line 71: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6e9971493 <main.main_Picture+47>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971498     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x404e000000000000 4633641066610819072    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x404e0000, 0x0, 0x0}, v2_double = {0x404e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x4e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x404e0000, 0x0, 0x0}, v2_int64 = {0x404e000000000000, 0x0}, uint128 = 0x404e000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x404e000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x404e000000000000`. `rip` was `0x7ff6e9971493` and is now `0x7ff6e9971498`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 133, line 72: `cvtss2sd xmm2, [Copy]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6e9971498 <main.main_Picture+52>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb90]        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e99714a0     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x404e000000000000 4633641066610819072    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0xf0    0x41
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x403e0000, 0x0, 0x0}, v2_double = {0x403e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x403e0000, 0x0, 0x0}, v2_int64 = {0x403e000000000000, 0x0}, uint128 = 0x403e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It makes a double (8 bytes) from the float 30. The result is 30. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6e9971498` and is now `0x7ff6e99714a0`. The instruction is 8 bytes long (`f3 0f 5a 15 90 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9ae0030`: `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 46 of 133, line 73: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6e99714a0 <main.main_Picture+60>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e9a8b010     140698458828816      * r8  0x403e000000000000 4629137466983448576  * rip    0x7ff6e99714a5     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x404e000000000000 4633641066610819072    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x0000000000000000
0x5ffe60:    0x0000000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x403e0000, 0x0, 0x0}, v2_double = {0x403e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x403e0000, 0x0, 0x0}, v2_int64 = {0x403e000000000000, 0x0}, uint128 = 0x403e000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x403e000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x403e000000000000`. `rip` was `0x7ff6e99714a0` and is now `0x7ff6e99714a5`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 133, line 74: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6e99714a5 <main.main_Picture+65>:    call   0x7ff6e9a89bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e99714aa     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x404e000000000000
0x5ffe60:    0x403e000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xc0c, 0xf423, 0x3f57, 0x3e39, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc0c, 0xf423, 0x3f57, 0x3e39, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf4230c0c, 0x3e393f57, 0x0, 0x0}, v2_double = {0x3e393f57f4230c0c, 0x0}, v16_int8 = {0xc, 0xc, 0x23, 0xf4, 0x57, 0x3f, 0x39, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xc0c, 0xf423, 0x3f57, 0x3e39, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf4230c0c, 0x3e393f57, 0x0, 0x0}, v2_int64 = {0x3e393f57f4230c0c, 0x0}, uint128 = 0x3e393f57f4230c0c}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3e25, 0xde62, 0xef3f, 0x3e23, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3e25, 0xde62, 0xef3f, 0x3e23, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde623e25, 0x3e23ef3f, 0x0, 0x0}, v2_double = {0x3e23ef3fde623e25, 0x0}, v16_int8 = {0x25, 0x3e, 0x62, 0xde, 0x3f, 0xef, 0x23, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3e25, 0xde62, 0xef3f, 0x3e23, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde623e25, 0x3e23ef3f, 0x0, 0x0}, v2_int64 = {0x3e23ef3fde623e25, 0x0}, uint128 = 0x3e23ef3fde623e25}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6e9a8b010` and is now `0x18`. `rcx` was `0x7ff6e9a8b014` and is now `0x5ffda0`. `rdx` was `0x404e000000000000` and is now `0x10000`. `r8` was `0x403e000000000000` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff6e99714a5` and is now `0x7ff6e99714aa`. The instruction is 5 bytes long (`e8 26 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 133, line 75: `dec r12d`

*one picture less*

```text
(gdb) x/i $rip
=> 0x7ff6e99714aa <main.main_Picture+70>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e99714ad     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x404e000000000000
0x5ffe60:    0x403e000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x7ff6e99714aa` and is now `0x7ff6e99714ad`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 133, line 76: `jnz .main_Picture`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff6e99714ad <main.main_Picture+73>:    jne    0x7ff6e9971464 <main.main_Picture>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971464     <main.main_Picture>
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x404e000000000000
0x5ffe60:    0x403e000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Picture`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6e99714ad` and is now `0x7ff6e9971464`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 133, line 64: `movss xmm0, [rbx]`

*load the goal*

```text
(gdb) x/i $rip
=> 0x7ff6e9971464 <main.main_Picture>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6e9a8b004
0x7ff6e9a8b004 <__data_start__+4>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971468     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x404e000000000000
0x5ffe60:    0x403e000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9a8b004
0x7ff6e9a8b004 <__data_start__+4>:    0x00    0x00    0x70    0x42
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6e9a8b004`. That is the address: `0x7ff6e9a8b004`. That is the place that we call `Places+4`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 60. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6e9971464` and is now `0x7ff6e9971468`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9a8b004` (`Places+4`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 51 of 133, line 65: `subss xmm0, [Copy]`

*way to it*

```text
(gdb) x/i $rip
=> 0x7ff6e9971468 <main.main_Picture+4>:    subss  xmm0,DWORD PTR [rip+0x16ebc0]        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971470     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x404e000000000000
0x5ffe60:    0x403e000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0xf0    0x41
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It calculates with the lowest float of each register: 60 − 30 = 30. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6e9971468` and is now `0x7ff6e9971470`. The instruction is 8 bytes long (`f3 0f 5c 05 c0 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9ae0030`: `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 52 of 133, line 66: `mulss xmm0, [Part]`

*only a part of it*

```text
(gdb) x/i $rip
=> 0x7ff6e9971470 <main.main_Picture+12>:    mulss  xmm0,DWORD PTR [rip+0x119b98]        # 0x7ff6e9a8b010 <Places_End>
(gdb) x/4xb 0x7ff6e9a8b010
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971478     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x404e000000000000
0x5ffe60:    0x403e000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9a8b010
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41700000, 0x0, 0x0, 0x0}, v2_double = {0x41700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4170, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41700000, 0x0, 0x0, 0x0}, v2_int64 = {0x41700000, 0x0}, uint128 = 0x41700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9a8b010`. That is the place that we call `Part`. It calculates with the lowest float of each register: 30 × 0.5 = 15. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6e9971470` and is now `0x7ff6e9971478`. The instruction is 8 bytes long (`f3 0f 59 05 98 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9a8b010` (`Part`): `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 53 of 133, line 67: `addss xmm0, [Copy]`

*from the old place*

```text
(gdb) x/i $rip
=> 0x7ff6e9971478 <main.main_Picture+20>:    addss  xmm0,DWORD PTR [rip+0x16ebb0]        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971480     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x404e000000000000
0x5ffe60:    0x403e000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0xf0    0x41
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It calculates with the lowest float of each register: 15 + 30 = 45. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6e9971478` and is now `0x7ff6e9971480`. The instruction is 8 bytes long (`f3 0f 58 05 b0 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9ae0030`: `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 54 of 133, line 68: `movss [Copy], xmm0`

*the copy is there now*

```text
(gdb) x/i $rip
=> 0x7ff6e9971480 <main.main_Picture+28>:    movss  DWORD PTR [rip+0x16eba8],xmm0        # 0x7ff6e9ae0030 <Copy>
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971488     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x404e000000000000
0x5ffe60:    0x403e000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9ae0030
0x7ff6e9ae0030 <Copy>:    0x00    0x00    0x34    0x42
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6e9ae0030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Copy]`. The number is 45.
- **Registers:**  `rip` was `0x7ff6e9971480` and is now `0x7ff6e9971488`. The instruction is 8 bytes long (`f3 0f 11 05 a8 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6e9ae0030` were `00 00 f0 41` and are now `00 00 34 42`. The lowest byte stands first. As a float that is 45.

#### Step 55 of 133, line 69: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6e9971488 <main.main_Picture+36>:    lea    rcx,[rip+0x119b85]        # 0x7ff6e9a8b014 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e997148f     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x404e000000000000
0x5ffe60:    0x403e000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6e9a8b014` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff6e9a8b014`. `rip` was `0x7ff6e9971488` and is now `0x7ff6e997148f`. The instruction is 7 bytes long (`48 8d 0d 85 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 133, line 70: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6e997148f <main.main_Picture+43>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6e9a8b004
0x7ff6e9a8b004 <__data_start__+4>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971493     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x404e000000000000
0x5ffe60:    0x403e000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/4xb 0x7ff6e9a8b004
0x7ff6e9a8b004 <__data_start__+4>:    0x00    0x00    0x70    0x42
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x404e0000, 0x0, 0x0}, v2_double = {0x404e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x4e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x404e0000, 0x0, 0x0}, v2_int64 = {0x404e000000000000, 0x0}, uint128 = 0x404e000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6e9a8b004`. That is the address: `0x7ff6e9a8b004`. That is the place that we call `Places+4`. It makes a double (8 bytes) from the float 60. The result is 60. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6e997148f` and is now `0x7ff6e9971493`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6e9a8b004` (`Places+4`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 57 of 133, line 71: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6e9971493 <main.main_Picture+47>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e9971498     <main.main_Picture+…
  rbx 0x7ff6e9a8b004     140698458828804        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6e9a8b014     140698458828820        r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x404e000000000000 4633641066610819072    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7d8a30           8227376                es     0x2b               43
  rbp 0x7ff6e9d03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7d85c0           8226240                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6e9d03490    0x404e000000000000
0x5ffe60:    0x403e000000000000    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff6e9d03490    0x00007ff6e99710c9
(gdb) x/45xb 0x7ff6e9a8b000
0x7ff6e9a8b000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x70    0x42
0x7ff6e9a8b008 <__data_start__+8>:    0x00    0x00    0x70    0x42    0x00    0x00    0xf0    0x42
0x7ff6e9a8b010 <Places_End>:    0x00    0x00    0x00    0x3f    0x68    0x6f    0x73    0x74
0x7ff6e9a8b018 <Form+4>:    0x20    0x25    0x34    0x2e    0x30    0x66    0x20    0x20
0x7ff6e9a8b020 <Form+12>:    0x20    0x63    0x6f    0x70    0x79    0x20    0x25    0x36
0x7ff6e9a8b028 <Form+20>:    0x2e    0x32    0x66    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x404e0000, 0x0, 0x0}, v2_double = {0x404e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x4e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x404e0000, 0x0, 0x0}, v2_int64 = {0x404e000000000000, 0x0}, uint128 = 0x404e000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x404e000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x404e000000000000`. `rip` was `0x7ff6e9971493` and is now `0x7ff6e9971498`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 57 of the 133 steps of `soft`.** You find all of them in the extra book [68-tour.pdf](../textbook/steps/68-tour.pdf).

---

## More Programs

The extra book [68-tour.pdf](../textbook/steps/68-tour.pdf) shows the steps of the other programs of this chapter, too: `broken` (79), `cells` (59), `fixed` (95).

[Back to Week 97](WEEK097.md)
