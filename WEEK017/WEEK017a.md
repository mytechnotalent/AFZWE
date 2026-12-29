# Week 17a: Every Line and Every Step in GDB

This is the second notebook of [Week 17](WEEK017.md), *Registers: One Box, Many Names from rax down to al*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `names.asm`: the source code

```nasm
;
; FILE: names.asm
;
; DESCRIPTION:
; Shows the names of one register, from 64 bits down to 8.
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
Text_Rbx:
  db        "rbx  %016llX", 10, 0                               ; line for all 64 bits
Text_Ebx:
  db        "ebx  %08X", 10, 0                                  ; line for the lower 32 bits
Text_Bx:
  db        "bx   %04X", 10, 0                                  ; line for the lower 16 bits
Text_Bh:
  db        "bh   %02X", 10, 0                                  ; line for bits 8 to 15
Text_Bl:
  db        "bl   %02X", 10, 0                                  ; line for the lowest byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows one register under five names.
;
; @details rbx never changes. Only the name decides which bits are read.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits
.main_Show:
  lea       rcx, [Text_Rbx]                                     ; load address of the line
  mov       rdx, rbx                                            ; load 64 bits
  call      printf                                              ; show it
  lea       rcx, [Text_Ebx]                                     ; load address of the line
  mov       edx, ebx                                            ; load 32 bits
  call      printf                                              ; show it
  lea       rcx, [Text_Bx]                                      ; load address of the line
  movzx     edx, bx                                             ; load 16 bits
  call      printf                                              ; show it
  lea       rcx, [Text_Bh]                                      ; load address of the line
  movzx     edx, bh                                             ; load bits 8 to 15
  call      printf                                              ; show it
  lea       rcx, [Text_Bl]                                      ; load address of the line
  movzx     edx, bl                                             ; load 8 bits
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                      | **What it does**                                             |
| -------- | ----------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                 | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`               | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                 | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`               | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text_Rbx:`                   | A name for the memory that follows. In the code, `Text_Rbx` is the address of its first byte, and `[Text_Rbx]` is what lies there. |
| 24       | `db "rbx %016llX", 10, 0`     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 25       | `Text_Ebx:`                   | A name for the memory that follows. In the code, `Text_Ebx` is the address of its first byte, and `[Text_Ebx]` is what lies there. |
| 26       | `db "ebx %08X", 10, 0`        | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Bx:`                    | A name for the memory that follows. In the code, `Text_Bx` is the address of its first byte, and `[Text_Bx]` is what lies there. |
| 28       | `db "bx %04X", 10, 0`         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Bh:`                    | A name for the memory that follows. In the code, `Text_Bh` is the address of its first byte, and `[Text_Bh]` is what lies there. |
| 30       | `db "bh %02X", 10, 0`         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 31       | `Text_Bl:`                    | A name for the memory that follows. In the code, `Text_Bl` is the address of its first byte, and `[Text_Bl]` is what lies there. |
| 32       | `db "bl %02X", 10, 0`         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `section .text`               | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `main:`                       | The function `main` begins here. What it does: Shows one register under five names. |
| 49       | `.main_Push_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 50       | `push rbx`                    | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `sub rsp, 32`                 | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 52       | `mov rbx, 0x1122334455667788` | It puts the number `0x1122334455667788` (1234605616436508552) into `rbx`. The old number in `rbx` is gone. No flag changes. |
| 53       | `.main_Show:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 54       | `lea rcx, [Text_Rbx]`         | It works out the address of `Text_Rbx` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `mov rdx, rbx`                | It copies the number in `rbx` into `rdx`. `rbx` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 56       | `call printf`                 | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 57       | `lea rcx, [Text_Ebx]`         | It works out the address of `Text_Ebx` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `mov edx, ebx`                | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 59       | `call printf`                 | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 60       | `lea rcx, [Text_Bx]`          | It works out the address of `Text_Bx` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `movzx edx, bx`               | It copies the number in `bx` (2 bytes) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 62       | `call printf`                 | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 63       | `lea rcx, [Text_Bh]`          | It works out the address of `Text_Bh` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `movzx edx, bh`               | It copies the number in `bh` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 65       | `call printf`                 | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 66       | `lea rcx, [Text_Bl]`          | It works out the address of `Text_Bl` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `movzx edx, bl`               | It copies the number in `bl` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 68       | `call printf`                 | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 69       | `.main_Pop_Registers:`        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 70       | `xor eax, eax`                | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 71       | `add rsp, 32`                 | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 72       | `pop rbx`                     | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 73       | `ret`                         | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `names` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK017
PS> nasm -f win64 names.asm
PS> gcc names.obj -o names.exe
PS> gdb -q .\names.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6719b1450 in main ()
(gdb) x/i $rip
=> 0x7ff6719b1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 17 names
```

#### Step 1 of 22, line 50: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6719b1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6719b7170     140696444694896        r8  0x6471e0           6582752              * rip    0x7ff6719b1451     <main+1>
  rbx 0x7ff6719b7040     140696444694592        r9  0x6436f8           6567672                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5cc5bac6337d     102004311864189        cs     0x33               51
  rdx 0x63def0           6545136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6719b14c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6719b7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6719b1450` and is now `0x7ff6719b1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 9b 71 f6 7f 00 00`. As a number that is `0x7ff6719b7040`.

#### Step 2 of 22, line 51: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6719b1451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6719b7170     140696444694896        r8  0x6471e0           6582752              * rip    0x7ff6719b1455     <main+5>
  rbx 0x7ff6719b7040     140696444694592        r9  0x6436f8           6567672                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5cc5bac6337d     102004311864189        cs     0x33               51
  rdx 0x63def0           6545136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6719b7040
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff6719b1451` and is now `0x7ff6719b1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 22, line 52: `mov rbx, 0x1122334455667788`

*fill all 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6719b1455 <main+5>:    movabs rbx,0x1122334455667788
(gdb) stepi
(gdb) info registers
  rax 0x7ff6719b7170     140696444694896        r8  0x6471e0           6582752              * rip    0x7ff6719b145f     <main.main_Show>
* rbx 0x1122334455667788 1234605616436508552    r9  0x6436f8           6567672                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x5cc5bac6337d     102004311864189        cs     0x33               51
  rdx 0x63def0           6545136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6719b7040
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It puts the number `0x1122334455667788` into `rbx`. That fills 8 bytes. Before, `rbx` held `0x7ff6719b7040`. That old number is gone now.
- **Registers:**  `rbx` was `0x7ff6719b7040` and is now `0x1122334455667788`. `rip` was `0x7ff6719b1455` and is now `0x7ff6719b145f`. The instruction is 10 bytes long (`48 bb 88 77 66 55 44 33 22 11`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 22, line 54: `lea rcx, [Text_Rbx]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6719b145f <main.main_Show>:    lea    rcx,[rip+0x1b9a]        # 0x7ff6719b3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6719b7170     140696444694896        r8  0x6471e0           6582752              * rip    0x7ff6719b1466     <main.main_Show+7>
  rbx 0x1122334455667788 1234605616436508552    r9  0x6436f8           6567672                eflags 0x206              [ PF IF ]
* rcx 0x7ff6719b3000     140696444678144        r10 0x5cc5bac6337d     102004311864189        cs     0x33               51
  rdx 0x63def0           6545136                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6719b7040
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6719b3000` goes into `rcx`. This is the address of `Text_Rbx`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6719b3000`. `rip` was `0x7ff6719b145f` and is now `0x7ff6719b1466`. The instruction is 7 bytes long (`48 8d 0d 9a 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 22, line 55: `mov rdx, rbx`

*load 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6719b1466 <main.main_Show+7>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6719b7170     140696444694896        r8  0x6471e0           6582752              * rip    0x7ff6719b1469     <main.main_Show+10>
  rbx 0x1122334455667788 1234605616436508552    r9  0x6436f8           6567672                eflags 0x206              [ PF IF ]
  rcx 0x7ff6719b3000     140696444678144        r10 0x5cc5bac6337d     102004311864189        cs     0x33               51
* rdx 0x1122334455667788 1234605616436508552    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6719b7040
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x1122334455667788`. Before, `rdx` held `0x63def0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x63def0` and is now `0x1122334455667788`. `rip` was `0x7ff6719b1466` and is now `0x7ff6719b1469`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 22, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6719b1469 <main.main_Show+10>:    call   0x7ff6719b2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b146e     <main.main_Show+15>
  rbx 0x1122334455667788 1234605616436508552  * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x1122334455667788
0x5ffe70:    0x00000000006471e0    0x00000000006436f8
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6719b7170` and is now `0x16`. `rcx` was `0x7ff6719b3000` and is now `0x5ffdb0`. `rdx` was `0x1122334455667788` and is now `0x10000`. `r8` was `0x6471e0` and is now `0x7ffffffffffffffc`. `r9` was `0x6436f8` and is now `0x2042`. `r10` was `0x5cc5bac6337d` and is now `0x5ffa70`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff6719b1469` and is now `0x7ff6719b146e`. The instruction is 5 bytes long (`e8 92 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 22, line 57: `lea rcx, [Text_Ebx]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6719b146e <main.main_Show+15>:    lea    rcx,[rip+0x1b99]        # 0x7ff6719b300e <Text_Ebx>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b1475     <main.main_Show+22>
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6719b300e     140696444678158        r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x1122334455667788
0x5ffe70:    0x00000000006471e0    0x00000000006436f8
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6719b300e` goes into `rcx`. This is the address of `Text_Ebx`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6719b300e`. `rip` was `0x7ff6719b146e` and is now `0x7ff6719b1475`. The instruction is 7 bytes long (`48 8d 0d 99 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 22, line 58: `mov edx, ebx`

*load 32 bits*

```text
(gdb) x/i $rip
=> 0x7ff6719b1475 <main.main_Show+22>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b1477     <main.main_Show+24>
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6719b300e     140696444678158        r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x55667788         1432778632             r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x1122334455667788
0x5ffe70:    0x00000000006471e0    0x00000000006436f8
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0x55667788`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x55667788`. `rip` was `0x7ff6719b1475` and is now `0x7ff6719b1477`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 22, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6719b1477 <main.main_Show+24>:    call   0x7ff6719b2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b147c     <main.main_Show+29>
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa78           6290040                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000055667788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x16` and is now `0xe`. `rcx` was `0x7ff6719b300e` and is now `0x5ffdb0`. `rdx` was `0x55667788` and is now `0x10000`. `r10` was `0x5ffa70` and is now `0x5ffa78`. `rip` was `0x7ff6719b1477` and is now `0x7ff6719b147c`. The instruction is 5 bytes long (`e8 84 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 22, line 60: `lea rcx, [Text_Bx]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6719b147c <main.main_Show+29>:    lea    rcx,[rip+0x1b96]        # 0x7ff6719b3019 <Text_Bx>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b1483     <main.main_Show+36>
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6719b3019     140696444678169        r10 0x5ffa78           6290040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000055667788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6719b3019` goes into `rcx`. This is the address of `Text_Bx`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6719b3019`. `rip` was `0x7ff6719b147c` and is now `0x7ff6719b1483`. The instruction is 7 bytes long (`48 8d 0d 96 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 22, line 61: `movzx edx, bx`

*load 16 bits*

```text
(gdb) x/i $rip
=> 0x7ff6719b1483 <main.main_Show+36>:    movzx  edx,bx
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b1486     <main.main_Show+39>
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6719b3019     140696444678169        r10 0x5ffa78           6290040                cs     0x33               51
* rdx 0x7788             30600                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000055667788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It takes the small number 30600 (in hex `0x7788`) from `bx` (2 bytes) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 30600 (in hex `0x7788`).
- **Registers:**  `rdx` was `0x10000` and is now `0x7788`. `rip` was `0x7ff6719b1483` and is now `0x7ff6719b1486`. The instruction is 3 bytes long (`0f b7 d3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 22, line 62: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6719b1486 <main.main_Show+39>:    call   0x7ff6719b2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b148b     <main.main_Show+44>
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7c           6290044                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000007788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xe` and is now `0xa`. `rcx` was `0x7ff6719b3019` and is now `0x5ffdb0`. `rdx` was `0x7788` and is now `0x10000`. `r10` was `0x5ffa78` and is now `0x5ffa7c`. `rip` was `0x7ff6719b1486` and is now `0x7ff6719b148b`. The instruction is 5 bytes long (`e8 75 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 22, line 63: `lea rcx, [Text_Bh]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6719b148b <main.main_Show+44>:    lea    rcx,[rip+0x1b92]        # 0x7ff6719b3024 <Text_Bh>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b1492     <main.main_Show+51>
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6719b3024     140696444678180        r10 0x5ffa7c           6290044                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000007788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6719b3024` goes into `rcx`. This is the address of `Text_Bh`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6719b3024`. `rip` was `0x7ff6719b148b` and is now `0x7ff6719b1492`. The instruction is 7 bytes long (`48 8d 0d 92 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 22, line 64: `movzx edx, bh`

*load bits 8 to 15*

```text
(gdb) x/i $rip
=> 0x7ff6719b1492 <main.main_Show+51>:    movzx  edx,bh
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b1495     <main.main_Show+54>
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6719b3024     140696444678180        r10 0x5ffa7c           6290044                cs     0x33               51
* rdx 0x77               119                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000007788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It takes the small number 119 (in hex `0x77`) from `bh` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 119 (in hex `0x77`).
- **Registers:**  `rdx` was `0x10000` and is now `0x77`. `rip` was `0x7ff6719b1492` and is now `0x7ff6719b1495`. The instruction is 3 bytes long (`0f b6 d7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 22, line 65: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6719b1495 <main.main_Show+54>:    call   0x7ff6719b2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b149a     <main.main_Show+59>
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000077
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xa` and is now `0x8`. `rcx` was `0x7ff6719b3024` and is now `0x5ffdb0`. `rdx` was `0x77` and is now `0x10000`. `r10` was `0x5ffa7c` and is now `0x5ffa7e`. `rip` was `0x7ff6719b1495` and is now `0x7ff6719b149a`. The instruction is 5 bytes long (`e8 66 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 22, line 66: `lea rcx, [Text_Bl]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6719b149a <main.main_Show+59>:    lea    rcx,[rip+0x1b8e]        # 0x7ff6719b302f <Text_Bl>
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b14a1     <main.main_Show+66>
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6719b302f     140696444678191        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000077
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6719b302f` goes into `rcx`. This is the address of `Text_Bl`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6719b302f`. `rip` was `0x7ff6719b149a` and is now `0x7ff6719b14a1`. The instruction is 7 bytes long (`48 8d 0d 8e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 22, line 67: `movzx edx, bl`

*load 8 bits*

```text
(gdb) x/i $rip
=> 0x7ff6719b14a1 <main.main_Show+66>:    movzx  edx,bl
(gdb) stepi
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b14a4     <main.main_Show+69>
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6719b302f     140696444678191        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x88               136                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000077
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It takes the small number `0x88` (with a sign that is -120) from `bl` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 136 (in hex `0x88`).
- **Registers:**  `rdx` was `0x10000` and is now `0x88`. `rip` was `0x7ff6719b14a1` and is now `0x7ff6719b14a4`. The instruction is 3 bytes long (`0f b6 d3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 22, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6719b14a4 <main.main_Show+69>:    call   0x7ff6719b2600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x8                8                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b14a9     <main.main_Pop_Regi…
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000088
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6719b302f` and is now `0x5ffdb0`. `rdx` was `0x88` and is now `0x10000`. `rip` was `0x7ff6719b14a4` and is now `0x7ff6719b14a9`. The instruction is 5 bytes long (`e8 57 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 22, line 70: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6719b14a9 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b14ab     <main.main_Pop_Regi…
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000088
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `8`.
- **Registers:**  `rax` was `0x8` and is now `0x0`. `rip` was `0x7ff6719b14a9` and is now `0x7ff6719b14ab`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 22, line 71: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6719b14ab <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b14af     <main.main_Pop_Regi…
  rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6719b7040    0x00007ff6719b10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6719b14c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff6719b14ab` and is now `0x7ff6719b14af`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 21 of 22, line 72: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6719b14af <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b14b0     <main.main_Pop_Regi…
* rbx 0x7ff6719b7040     140696444694592        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6719b10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6719b14c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6719b7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x1122334455667788` and is now `0x7ff6719b7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6719b14af` and is now `0x7ff6719b14b0`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 9b 71 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 22 of 22, line 73: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6719b14b0 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6719b10c9     <__tmainCRTStartup+…
  rbx 0x7ff6719b7040     140696444694592        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x63def0           6545136                es     0x2b               43
  rbp 0x7ff6719b7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x63de70           6545008                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6719b14c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/58xb 0x7ff6719b3000
0x7ff6719b3000 <__data_start__>:    0x72    0x62    0x78    0x20    0x20    0x25    0x30    0x31
0x7ff6719b3008 <__data_start__+8>:    0x36    0x6c    0x6c    0x58    0x0a    0x00    0x65    0x62
0x7ff6719b3010 <Text_Ebx+2>:    0x78    0x20    0x20    0x25    0x30    0x38    0x58    0x0a
0x7ff6719b3018 <Text_Ebx+10>:    0x00    0x62    0x78    0x20    0x20    0x20    0x25    0x30
0x7ff6719b3020 <Text_Bx+7>:    0x34    0x58    0x0a    0x00    0x62    0x68    0x20    0x20
0x7ff6719b3028 <Text_Bh+4>:    0x20    0x25    0x30    0x32    0x58    0x0a    0x00    0x62
0x7ff6719b3030 <Text_Bl+1>:    0x6c    0x20    0x20    0x20    0x25    0x30    0x32    0x58
0x7ff6719b3038 <Text_Bl+9>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6719b10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6719b14b0` and is now `0x7ff6719b10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 9b 71 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `write.asm`: the source code

```nasm
;
; FILE: write.asm
;
; DESCRIPTION:
; Writes to a part of a register and shows the whole.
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
Text_Bl:
  db        "after bl   %016llX", 10, 0                         ; line for the first test
Text_Bx:
  db        "after bx   %016llX", 10, 0                         ; line for the second test
Text_Ebx:
  db        "after ebx  %016llX", 10, 0                         ; line for the third test

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes to bl, bx and ebx.
;
; @details Small parts leave the rest alone. A write to ebx clears the upper half.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Byte:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits
  mov       bl, 0xFF                                            ; write the lowest byte
  lea       rcx, [Text_Bl]                                      ; load address of the line
  mov       rdx, rbx                                            ; load the whole register
  call      printf                                              ; show it
.main_Word:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits again
  mov       bx, 0xFFFF                                          ; write the lowest two bytes
  lea       rcx, [Text_Bx]                                      ; load address of the line
  mov       rdx, rbx                                            ; load the whole register
  call      printf                                              ; show it
.main_Dword:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits again
  mov       ebx, 0xFFFFFFFF                                     ; write the lower half
  lea       rcx, [Text_Ebx]                                     ; load address of the line
  mov       rdx, rbx                                            ; load the whole register
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                 | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text_Bl:`                      | A name for the memory that follows. In the code, `Text_Bl` is the address of its first byte, and `[Text_Bl]` is what lies there. |
| 24       | `db "after bl %016llX", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 25       | `Text_Bx:`                      | A name for the memory that follows. In the code, `Text_Bx` is the address of its first byte, and `[Text_Bx]` is what lies there. |
| 26       | `db "after bx %016llX", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Ebx:`                     | A name for the memory that follows. In the code, `Text_Ebx` is the address of its first byte, and `[Text_Ebx]` is what lies there. |
| 28       | `db "after ebx %016llX", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                         | The function `main` begins here. What it does: Writes to bl, bx and ebx. |
| 45       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `sub rsp, 32`                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 48       | `.main_Byte:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Byte`. |
| 49       | `mov rbx, 0x1122334455667788`   | It puts the number `0x1122334455667788` (1234605616436508552) into `rbx`. The old number in `rbx` is gone. No flag changes. |
| 50       | `mov bl, 0xFF`                  | It puts the number `0xFF` (255) into `bl`. The old number in `bl` is gone. No flag changes. |
| 51       | `lea rcx, [Text_Bl]`            | It works out the address of `Text_Bl` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 52       | `mov rdx, rbx`                  | It copies the number in `rbx` into `rdx`. `rbx` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 53       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 54       | `.main_Word:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Word`. |
| 55       | `mov rbx, 0x1122334455667788`   | It puts the number `0x1122334455667788` (1234605616436508552) into `rbx`. The old number in `rbx` is gone. No flag changes. |
| 56       | `mov bx, 0xFFFF`                | It puts the number `0xFFFF` (65535) into `bx`. The old number in `bx` is gone. No flag changes. |
| 57       | `lea rcx, [Text_Bx]`            | It works out the address of `Text_Bx` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `mov rdx, rbx`                  | It copies the number in `rbx` into `rdx`. `rbx` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 59       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 60       | `.main_Dword:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Dword`. |
| 61       | `mov rbx, 0x1122334455667788`   | It puts the number `0x1122334455667788` (1234605616436508552) into `rbx`. The old number in `rbx` is gone. No flag changes. |
| 62       | `mov ebx, 0xFFFFFFFF`           | It puts the number `0xFFFFFFFF` (4294967295) into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 63       | `lea rcx, [Text_Ebx]`           | It works out the address of `Text_Ebx` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `mov rdx, rbx`                  | It copies the number in `rbx` into `rdx`. `rbx` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 65       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 66       | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 67       | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 68       | `add rsp, 32`                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 69       | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 70       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `write` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK017
PS> nasm -f win64 write.asm
PS> gcc write.obj -o write.exe
PS> gdb -q .\write.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6a2ec1450 in main ()
(gdb) x/i $rip
=> 0x7ff6a2ec1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 17 write
```

#### Step 1 of 21, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a2ec7170     140697272086896        r8  0x1071e0           1077728              * rip    0x7ff6a2ec1451     <main+1>
  rbx 0x7ff6a2ec7040     140697272086592        r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6f1072e4a082     122116437745794        cs     0x33               51
  rdx 0xfdef0            1040112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6a2ec14c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6a2ec7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6a2ec1450` and is now `0x7ff6a2ec1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 ec a2 f6 7f 00 00`. As a number that is `0x7ff6a2ec7040`.

#### Step 2 of 21, line 47: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec1451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a2ec7170     140697272086896        r8  0x1071e0           1077728              * rip    0x7ff6a2ec1455     <main.main_Byte>
  rbx 0x7ff6a2ec7040     140697272086592        r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6f1072e4a082     122116437745794        cs     0x33               51
  rdx 0xfdef0            1040112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a2ec7040
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff6a2ec1451` and is now `0x7ff6a2ec1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 21, line 49: `mov rbx, 0x1122334455667788`

*fill all 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec1455 <main.main_Byte>:    movabs rbx,0x1122334455667788
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a2ec7170     140697272086896        r8  0x1071e0           1077728              * rip    0x7ff6a2ec145f     <main.main_Byte+10>
* rbx 0x1122334455667788 1234605616436508552    r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6f1072e4a082     122116437745794        cs     0x33               51
  rdx 0xfdef0            1040112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a2ec7040
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It puts the number `0x1122334455667788` into `rbx`. That fills 8 bytes. Before, `rbx` held `0x7ff6a2ec7040`. That old number is gone now.
- **Registers:**  `rbx` was `0x7ff6a2ec7040` and is now `0x1122334455667788`. `rip` was `0x7ff6a2ec1455` and is now `0x7ff6a2ec145f`. The instruction is 10 bytes long (`48 bb 88 77 66 55 44 33 22 11`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 21, line 50: `mov bl, 0xFF`

*write the lowest byte*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec145f <main.main_Byte+10>:    mov    bl,0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a2ec7170     140697272086896        r8  0x1071e0           1077728              * rip    0x7ff6a2ec1461     <main.main_Byte+12>
* rbx 0x11223344556677ff 1234605616436508671    r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x6f1072e4a082     122116437745794        cs     0x33               51
  rdx 0xfdef0            1040112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a2ec7040
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It puts the number 255 (in hex `0xff`) into `bl`. That fills 1 byte. Before, `bl` held `0x88` (with a sign that is -120). That old number is gone now. `bl` is only 1 byte of `rbx`. The other bytes of `rbx` stay as they were.
- **Registers:**  `rbx` was `0x1122334455667788` and is now `0x11223344556677ff`. `rip` was `0x7ff6a2ec145f` and is now `0x7ff6a2ec1461`. The instruction is 2 bytes long (`b3 ff`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 21, line 51: `lea rcx, [Text_Bl]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec1461 <main.main_Byte+12>:    lea    rcx,[rip+0x1b98]        # 0x7ff6a2ec3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a2ec7170     140697272086896        r8  0x1071e0           1077728              * rip    0x7ff6a2ec1468     <main.main_Byte+19>
  rbx 0x11223344556677ff 1234605616436508671    r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
* rcx 0x7ff6a2ec3000     140697272070144        r10 0x6f1072e4a082     122116437745794        cs     0x33               51
  rdx 0xfdef0            1040112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a2ec7040
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6a2ec3000` goes into `rcx`. This is the address of `Text_Bl`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6a2ec3000`. `rip` was `0x7ff6a2ec1461` and is now `0x7ff6a2ec1468`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 21, line 52: `mov rdx, rbx`

*load the whole register*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec1468 <main.main_Byte+19>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6a2ec7170     140697272086896        r8  0x1071e0           1077728              * rip    0x7ff6a2ec146b     <main.main_Byte+22>
  rbx 0x11223344556677ff 1234605616436508671    r9  0x1036f8           1062648                eflags 0x206              [ PF IF ]
  rcx 0x7ff6a2ec3000     140697272070144        r10 0x6f1072e4a082     122116437745794        cs     0x33               51
* rdx 0x11223344556677ff 1234605616436508671    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6a2ec7040
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x11223344556677ff`. Before, `rdx` held `0xfdef0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0xfdef0` and is now `0x11223344556677ff`. `rip` was `0x7ff6a2ec1468` and is now `0x7ff6a2ec146b`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 21, line 53: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec146b <main.main_Byte+22>:    call   0x7ff6a2ec2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1c               28                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec1470     <main.main_Word>
  rbx 0x11223344556677ff 1234605616436508671  * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x11223344556677ff
0x5ffe70:    0x00000000001071e0    0x00000000001036f8
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 28 (in hex `0x1c`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6a2ec7170` and is now `0x1c`. `rcx` was `0x7ff6a2ec3000` and is now `0x5ffdb0`. `rdx` was `0x11223344556677ff` and is now `0x10000`. `r8` was `0x1071e0` and is now `0x7ffffffffffffffc`. `r9` was `0x1036f8` and is now `0x2042`. `r10` was `0x6f1072e4a082` and is now `0x5ffa70`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff6a2ec146b` and is now `0x7ff6a2ec1470`. The instruction is 5 bytes long (`e8 90 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 21, line 55: `mov rbx, 0x1122334455667788`

*fill all 64 bits again*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec1470 <main.main_Word>:    movabs rbx,0x1122334455667788
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec147a     <main.main_Word+10>
* rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x11223344556677ff
0x5ffe70:    0x00000000001071e0    0x00000000001036f8
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It puts the number `0x1122334455667788` into `rbx`. That fills 8 bytes. Before, `rbx` held `0x11223344556677ff`. That old number is gone now.
- **Registers:**  `rbx` was `0x11223344556677ff` and is now `0x1122334455667788`. `rip` was `0x7ff6a2ec1470` and is now `0x7ff6a2ec147a`. The instruction is 10 bytes long (`48 bb 88 77 66 55 44 33 22 11`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 21, line 56: `mov bx, 0xFFFF`

*write the lowest two bytes*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec147a <main.main_Word+10>:    mov    bx,0xffff
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec147e     <main.main_Word+14>
* rbx 0x112233445566ffff 1234605616436543487    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x11223344556677ff
0x5ffe70:    0x00000000001071e0    0x00000000001036f8
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It puts the number 65535 (in hex `0xffff`) into `bx`. That fills 2 bytes. Before, `bx` held 30600 (in hex `0x7788`). That old number is gone now. `bx` is only 2 bytes of `rbx`. The other bytes of `rbx` stay as they were.
- **Registers:**  `rbx` was `0x1122334455667788` and is now `0x112233445566ffff`. `rip` was `0x7ff6a2ec147a` and is now `0x7ff6a2ec147e`. The instruction is 4 bytes long (`66 bb ff ff`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 21, line 57: `lea rcx, [Text_Bx]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec147e <main.main_Word+14>:    lea    rcx,[rip+0x1b8f]        # 0x7ff6a2ec3014 <Text_Bx>
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec1485     <main.main_Word+21>
  rbx 0x112233445566ffff 1234605616436543487    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6a2ec3014     140697272070164        r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x11223344556677ff
0x5ffe70:    0x00000000001071e0    0x00000000001036f8
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6a2ec3014` goes into `rcx`. This is the address of `Text_Bx`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6a2ec3014`. `rip` was `0x7ff6a2ec147e` and is now `0x7ff6a2ec1485`. The instruction is 7 bytes long (`48 8d 0d 8f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 21, line 58: `mov rdx, rbx`

*load the whole register*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec1485 <main.main_Word+21>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec1488     <main.main_Word+24>
  rbx 0x112233445566ffff 1234605616436543487    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6a2ec3014     140697272070164        r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x112233445566ffff 1234605616436543487    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x11223344556677ff
0x5ffe70:    0x00000000001071e0    0x00000000001036f8
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x112233445566ffff`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x112233445566ffff`. `rip` was `0x7ff6a2ec1485` and is now `0x7ff6a2ec1488`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 21, line 59: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec1488 <main.main_Word+24>:    call   0x7ff6a2ec2600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x1c               28                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec148d     <main.main_Dword>
  rbx 0x112233445566ffff 1234605616436543487    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x112233445566ffff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 28 (in hex `0x1c`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6a2ec3014` and is now `0x5ffdb0`. `rdx` was `0x112233445566ffff` and is now `0x10000`. `rip` was `0x7ff6a2ec1488` and is now `0x7ff6a2ec148d`. The instruction is 5 bytes long (`e8 73 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 21, line 61: `mov rbx, 0x1122334455667788`

*fill all 64 bits again*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec148d <main.main_Dword>:    movabs rbx,0x1122334455667788
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec1497     <main.main_Dword+10>
* rbx 0x1122334455667788 1234605616436508552    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x112233445566ffff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It puts the number `0x1122334455667788` into `rbx`. That fills 8 bytes. Before, `rbx` held `0x112233445566ffff`. That old number is gone now.
- **Registers:**  `rbx` was `0x112233445566ffff` and is now `0x1122334455667788`. `rip` was `0x7ff6a2ec148d` and is now `0x7ff6a2ec1497`. The instruction is 10 bytes long (`48 bb 88 77 66 55 44 33 22 11`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 21, line 62: `mov ebx, 0xFFFFFFFF`

*write the lower half*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec1497 <main.main_Dword+10>:    mov    ebx,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec149c     <main.main_Dword+15>
* rbx 0xffffffff         4294967295             r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x112233445566ffff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It puts the number `0xffffffff` into `ebx`. That fills 4 bytes. Before, `ebx` held `0x55667788`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x1122334455667788` and is now `0xffffffff`. `rip` was `0x7ff6a2ec1497` and is now `0x7ff6a2ec149c`. The instruction is 5 bytes long (`bb ff ff ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 21, line 63: `lea rcx, [Text_Ebx]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec149c <main.main_Dword+15>:    lea    rcx,[rip+0x1b85]        # 0x7ff6a2ec3028 <Text_Ebx>
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec14a3     <main.main_Dword+22>
  rbx 0xffffffff         4294967295             r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6a2ec3028     140697272070184        r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x112233445566ffff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6a2ec3028` goes into `rcx`. This is the address of `Text_Ebx`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6a2ec3028`. `rip` was `0x7ff6a2ec149c` and is now `0x7ff6a2ec14a3`. The instruction is 7 bytes long (`48 8d 0d 85 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 21, line 64: `mov rdx, rbx`

*load the whole register*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec14a3 <main.main_Dword+22>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1c               28                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec14a6     <main.main_Dword+25>
  rbx 0xffffffff         4294967295             r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6a2ec3028     140697272070184        r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0xffffffff         4294967295             r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x112233445566ffff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0xffffffff`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0xffffffff`. `rip` was `0x7ff6a2ec14a3` and is now `0x7ff6a2ec14a6`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 21, line 65: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec14a6 <main.main_Dword+25>:    call   0x7ff6a2ec2600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x1c               28                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec14ab     <main.main_Pop_Regi…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa78           6290040                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000ffffffff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 28 (in hex `0x1c`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6a2ec3028` and is now `0x5ffdb0`. `rdx` was `0xffffffff` and is now `0x10000`. `r10` was `0x5ffa70` and is now `0x5ffa78`. `rip` was `0x7ff6a2ec14a6` and is now `0x7ff6a2ec14ab`. The instruction is 5 bytes long (`e8 55 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 21, line 67: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec14ab <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec14ad     <main.main_Pop_Regi…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa78           6290040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000ffffffff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 28 (in hex `0x1c`).
- **Registers:**  `rax` was `0x1c` and is now `0x0`. `rip` was `0x7ff6a2ec14ab` and is now `0x7ff6a2ec14ad`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 21, line 68: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec14ad <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec14b1     <main.main_Pop_Regi…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa78           6290040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6a2ec7040    0x00007ff6a2ec10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6a2ec14c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff6a2ec14ad` and is now `0x7ff6a2ec14b1`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 20 of 21, line 69: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec14b1 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec14b2     <main.main_Pop_Regi…
* rbx 0x7ff6a2ec7040     140697272086592        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa78           6290040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6a2ec10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6a2ec14c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6a2ec7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xffffffff` and is now `0x7ff6a2ec7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff6a2ec14b1` and is now `0x7ff6a2ec14b2`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 ec a2 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 21 of 21, line 70: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6a2ec14b2 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6a2ec10c9     <__tmainCRTStartup+…
  rbx 0x7ff6a2ec7040     140697272086592        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa78           6290040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0xfdef0            1040112                es     0x2b               43
  rbp 0x7ff6a2ec7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0xfde70            1039984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6a2ec14c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/60xb 0x7ff6a2ec3000
0x7ff6a2ec3000 <__data_start__>:    0x61    0x66    0x74    0x65    0x72    0x20    0x62    0x6c
0x7ff6a2ec3008 <__data_start__+8>:    0x20    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3010 <__data_start__+16>:    0x6c    0x58    0x0a    0x00    0x61    0x66    0x74    0x65
0x7ff6a2ec3018 <Text_Bx+4>:    0x72    0x20    0x62    0x78    0x20    0x20    0x20    0x25
0x7ff6a2ec3020 <Text_Bx+12>:    0x30    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
0x7ff6a2ec3028 <Text_Ebx>:    0x61    0x66    0x74    0x65    0x72    0x20    0x65    0x62
0x7ff6a2ec3030 <Text_Ebx+8>:    0x78    0x20    0x20    0x25    0x30    0x31    0x36    0x6c
0x7ff6a2ec3038 <Text_Ebx+16>:    0x6c    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6a2ec10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6a2ec14b2` and is now `0x7ff6a2ec10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 ec a2 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [13-registers.pdf](../textbook/steps/13-registers.pdf) shows the steps of the other programs of this chapter, too: `fixed` (4), `gaps` (3), `green` (3), `order` (4), `pair` (4), `trace` (8).

[Back to Week 17](WEEK017.md)
