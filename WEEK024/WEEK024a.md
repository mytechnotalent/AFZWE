# Week 24a: Every Line and Every Step in GDB

This is the second notebook of [Week 24](WEEK024.md), *Reading and Writing Memory: Names, Addresses and Square Brackets*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `sizes.asm`: the source code

```nasm
;
; FILE: sizes.asm
;
; DESCRIPTION:
; Reads the same address with four sizes.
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
Number:
  dq        0x1122334455667788                                  ; eight bytes
Text_Byte:
  db        "byte   %02X", 10, 0                                ; line for one byte
Text_Word:
  db        "word   %04X", 10, 0                                ; line for two bytes
Text_Dword:
  db        "dword  %08X", 10, 0                                ; line for four bytes
Text_Qword:
  db        "qword  %016llX", 10, 0                             ; line for eight bytes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads one, two, four and eight bytes.
;
; @details The address is always the same.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Show:
  lea       rcx, [Text_Byte]                                    ; load address of the line
  movzx     edx, byte [Number]                                  ; read one byte
  call      printf                                              ; show it
  lea       rcx, [Text_Word]                                    ; load address of the line
  movzx     edx, word [Number]                                  ; read two bytes
  call      printf                                              ; show it
  lea       rcx, [Text_Dword]                                   ; load address of the line
  mov       edx, [Number]                                       ; read four bytes
  call      printf                                              ; show it
  lea       rcx, [Text_Qword]                                   ; load address of the line
  mov       rdx, [Number]                                       ; read eight bytes
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                    | **What it does**                                             |
| -------- | --------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`               | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`             | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`               | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`             | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Number:`                   | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 24       | `dq 0x1122334455667788`     | It writes a number into memory. `dq` means 8 bytes for each number. |
| 25       | `Text_Byte:`                | A name for the memory that follows. In the code, `Text_Byte` is the address of its first byte, and `[Text_Byte]` is what lies there. |
| 26       | `db "byte %02X", 10, 0`     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Word:`                | A name for the memory that follows. In the code, `Text_Word` is the address of its first byte, and `[Text_Word]` is what lies there. |
| 28       | `db "word %04X", 10, 0`     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Dword:`               | A name for the memory that follows. In the code, `Text_Dword` is the address of its first byte, and `[Text_Dword]` is what lies there. |
| 30       | `db "dword %08X", 10, 0`    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 31       | `Text_Qword:`               | A name for the memory that follows. In the code, `Text_Qword` is the address of its first byte, and `[Text_Qword]` is what lies there. |
| 32       | `db "qword %016llX", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `section .text`             | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `main:`                     | The function `main` begins here. What it does: Reads one, two, four and eight bytes. |
| 49       | `.main_Push_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 50       | `sub rsp, 40`               | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 51       | `.main_Show:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 52       | `lea rcx, [Text_Byte]`      | It works out the address of `Text_Byte` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 53       | `movzx edx, byte [Number]`  | It copies the number in memory at the place that is called `Number` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 54       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 55       | `lea rcx, [Text_Word]`      | It works out the address of `Text_Word` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `movzx edx, word [Number]`  | It copies the number in memory at the place that is called `Number` (2 bytes) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 57       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 58       | `lea rcx, [Text_Dword]`     | It works out the address of `Text_Dword` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 59       | `mov edx, [Number]`         | It goes to the memory at the place that is called `Number`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 60       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 61       | `lea rcx, [Text_Qword]`     | It works out the address of `Text_Qword` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `mov rdx, [Number]`         | It goes to the memory at the place that is called `Number`, reads 8 bytes and copies them into `rdx`. The memory keeps its number. The old number in `rdx` is gone. No flag changes. |
| 63       | `call printf`               | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 64       | `.main_Pop_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 65       | `xor eax, eax`              | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 66       | `add rsp, 40`               | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 67       | `ret`                       | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `sizes` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK024
PS> nasm -f win64 sizes.asm
PS> gcc sizes.obj -o sizes.exe
PS> gdb -q .\sizes.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6356e1450 in main ()
(gdb) x/i $rip
=> 0x7ff6356e1450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 24 sizes
```

#### Step 1 of 16, line 50: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6356e1450 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6356e7170     140695435112816        r8  0x8071a0           8417696              * rip    0x7ff6356e1454     <main.main_Show>
  rbx 0x7ff6356e7040     140695435112512        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1bb768362ce2     30474541346018         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6356e7040
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff6356e1450` and is now `0x7ff6356e1454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 16, line 52: `lea rcx, [Text_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6356e1454 <main.main_Show>:    lea    rcx,[rip+0x1bad]        # 0x7ff6356e3008 <Text_Byte>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6356e7170     140695435112816        r8  0x8071a0           8417696              * rip    0x7ff6356e145b     <main.main_Show+7>
  rbx 0x7ff6356e7040     140695435112512        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
* rcx 0x7ff6356e3008     140695435096072        r10 0x1bb768362ce2     30474541346018         cs     0x33               51
  rdx 0x7fded0           8380112                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6356e7040
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6356e3008` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6356e3008`. `rip` was `0x7ff6356e1454` and is now `0x7ff6356e145b`. The instruction is 7 bytes long (`48 8d 0d ad 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 16, line 53: `movzx edx, byte [Number]`

*read one byte*

```text
(gdb) x/i $rip
=> 0x7ff6356e145b <main.main_Show+7>:    movzx  edx,BYTE PTR [rip+0x1b9e]        # 0x7ff6356e3000 <__data_start__>
(gdb) x/1xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88
(gdb) stepi
(gdb) info registers
  rax 0x7ff6356e7170     140695435112816        r8  0x8071a0           8417696              * rip    0x7ff6356e1462     <main.main_Show+14>
  rbx 0x7ff6356e7040     140695435112512        r9  0x803698           8402584                eflags 0x206              [ PF IF ]
  rcx 0x7ff6356e3008     140695435096072        r10 0x1bb768362ce2     30474541346018         cs     0x33               51
* rdx 0x88               136                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6356e7040
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6356e3000`. That is the place that we call `Number`. It takes the small number `0x88` (with a sign that is -120) from the memory at `[Number]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 136 (in hex `0x88`).
- **Registers:**  `rdx` was `0x7fded0` and is now `0x88`. `rip` was `0x7ff6356e145b` and is now `0x7ff6356e1462`. The instruction is 7 bytes long (`0f b6 15 9e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6356e3000` (`Number`): `88`. The lowest byte stands first. Reading does not change them.

#### Step 4 of 16, line 54: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6356e1462 <main.main_Show+14>:    call   0x7ff6356e2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e1467     <main.main_Show+19>
  rbx 0x7ff6356e7040     140695435112512      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000088
0x5ffe70:    0x00000000008071a0    0x0000000000803698
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6356e7170` and is now `0xa`. `rcx` was `0x7ff6356e3008` and is now `0x5ffdb0`. `rdx` was `0x88` and is now `0x10000`. `r8` was `0x8071a0` and is now `0x7ffffffffffffffc`. `r9` was `0x803698` and is now `0x2042`. `r10` was `0x1bb768362ce2` and is now `0x5ffa7e`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff6356e1462` and is now `0x7ff6356e1467`. The instruction is 5 bytes long (`e8 99 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 5 of 16, line 55: `lea rcx, [Text_Word]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6356e1467 <main.main_Show+19>:    lea    rcx,[rip+0x1ba7]        # 0x7ff6356e3015 <Text_Word>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e146e     <main.main_Show+26>
  rbx 0x7ff6356e7040     140695435112512        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6356e3015     140695435096085        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000088
0x5ffe70:    0x00000000008071a0    0x0000000000803698
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6356e3015` goes into `rcx`. This is the address of `Text_Word`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6356e3015`. `rip` was `0x7ff6356e1467` and is now `0x7ff6356e146e`. The instruction is 7 bytes long (`48 8d 0d a7 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 16, line 56: `movzx edx, word [Number]`

*read two bytes*

```text
(gdb) x/i $rip
=> 0x7ff6356e146e <main.main_Show+26>:    movzx  edx,WORD PTR [rip+0x1b8b]        # 0x7ff6356e3000 <__data_start__>
(gdb) x/2xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e1475     <main.main_Show+33>
  rbx 0x7ff6356e7040     140695435112512        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6356e3015     140695435096085        r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x7788             30600                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000088
0x5ffe70:    0x00000000008071a0    0x0000000000803698
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/2xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6356e3000`. That is the place that we call `Number`. It takes the small number 30600 (in hex `0x7788`) from the memory at `[Number]` (2 bytes) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 30600 (in hex `0x7788`).
- **Registers:**  `rdx` was `0x10000` and is now `0x7788`. `rip` was `0x7ff6356e146e` and is now `0x7ff6356e1475`. The instruction is 7 bytes long (`0f b7 15 8b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6356e3000` (`Number`): `88 77`. The lowest byte stands first. Reading does not change them. As a number that is 30600 (in hex `0x7788`).

#### Step 7 of 16, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6356e1475 <main.main_Show+33>:    call   0x7ff6356e2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e147a     <main.main_Show+38>
  rbx 0x7ff6356e7040     140695435112512        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7c           6290044                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000007788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 12 (in hex `0xc`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xa` and is now `0xc`. `rcx` was `0x7ff6356e3015` and is now `0x5ffdb0`. `rdx` was `0x7788` and is now `0x10000`. `r10` was `0x5ffa7e` and is now `0x5ffa7c`. `rip` was `0x7ff6356e1475` and is now `0x7ff6356e147a`. The instruction is 5 bytes long (`e8 86 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 16, line 58: `lea rcx, [Text_Dword]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6356e147a <main.main_Show+38>:    lea    rcx,[rip+0x1ba1]        # 0x7ff6356e3022 <Text_Dword>
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e1481     <main.main_Show+45>
  rbx 0x7ff6356e7040     140695435112512        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6356e3022     140695435096098        r10 0x5ffa7c           6290044                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000007788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6356e3022` goes into `rcx`. This is the address of `Text_Dword`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6356e3022`. `rip` was `0x7ff6356e147a` and is now `0x7ff6356e1481`. The instruction is 7 bytes long (`48 8d 0d a1 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 16, line 59: `mov edx, [Number]`

*read four bytes*

```text
(gdb) x/i $rip
=> 0x7ff6356e1481 <main.main_Show+45>:    mov    edx,DWORD PTR [rip+0x1b79]        # 0x7ff6356e3000 <__data_start__>
(gdb) x/4xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e1487     <main.main_Show+51>
  rbx 0x7ff6356e7040     140695435112512        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6356e3022     140695435096098        r10 0x5ffa7c           6290044                cs     0x33               51
* rdx 0x55667788         1432778632             r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000007788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6356e3000`. That is the place that we call `Number`. It copies 4 bytes from the memory at `[Number]` into `edx`. The number is `0x55667788`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[Number]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x55667788`. `rip` was `0x7ff6356e1481` and is now `0x7ff6356e1487`. The instruction is 6 bytes long (`8b 15 79 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6356e3000` (`Number`): `88 77 66 55`. The lowest byte stands first. Reading does not change them. As a number that is `0x55667788`.

#### Step 10 of 16, line 60: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6356e1487 <main.main_Show+51>:    call   0x7ff6356e2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e148c     <main.main_Show+56>
  rbx 0x7ff6356e7040     140695435112512        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa78           6290040                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000055667788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 16 (in hex `0x10`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x10`. `rcx` was `0x7ff6356e3022` and is now `0x5ffdb0`. `rdx` was `0x55667788` and is now `0x10000`. `r10` was `0x5ffa7c` and is now `0x5ffa78`. `rip` was `0x7ff6356e1487` and is now `0x7ff6356e148c`. The instruction is 5 bytes long (`e8 74 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 16, line 61: `lea rcx, [Text_Qword]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6356e148c <main.main_Show+56>:    lea    rcx,[rip+0x1b9c]        # 0x7ff6356e302f <Text_Qword>
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e1493     <main.main_Show+63>
  rbx 0x7ff6356e7040     140695435112512        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6356e302f     140695435096111        r10 0x5ffa78           6290040                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000055667788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6356e302f` goes into `rcx`. This is the address of `Text_Qword`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6356e302f`. `rip` was `0x7ff6356e148c` and is now `0x7ff6356e1493`. The instruction is 7 bytes long (`48 8d 0d 9c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 16, line 62: `mov rdx, [Number]`

*read eight bytes*

```text
(gdb) x/i $rip
=> 0x7ff6356e1493 <main.main_Show+63>:    mov    rdx,QWORD PTR [rip+0x1b66]        # 0x7ff6356e3000 <__data_start__>
(gdb) x/8xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
(gdb) stepi
(gdb) info registers
  rax 0x10               16                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e149a     <main.main_Show+70>
  rbx 0x7ff6356e7040     140695435112512        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6356e302f     140695435096111        r10 0x5ffa78           6290040                cs     0x33               51
* rdx 0x1122334455667788 1234605616436508552    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000055667788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/8xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6356e3000`. That is the place that we call `Number`. It copies 8 bytes from the memory at `[Number]` into `rdx`. The number is `0x1122334455667788`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[Number]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x1122334455667788`. `rip` was `0x7ff6356e1493` and is now `0x7ff6356e149a`. The instruction is 7 bytes long (`48 8b 15 66 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6356e3000` (`Number`): `88 77 66 55 44 33 22 11`. The lowest byte stands first. Reading does not change them. As a number that is `0x1122334455667788`.

#### Step 13 of 16, line 63: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6356e149a <main.main_Show+70>:    call   0x7ff6356e2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e149f     <main.main_Pop_Regi…
  rbx 0x7ff6356e7040     140695435112512        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa70           6290032                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x1122334455667788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x10` and is now `0x18`. `rcx` was `0x7ff6356e302f` and is now `0x5ffdb0`. `rdx` was `0x1122334455667788` and is now `0x10000`. `r10` was `0x5ffa78` and is now `0x5ffa70`. `rip` was `0x7ff6356e149a` and is now `0x7ff6356e149f`. The instruction is 5 bytes long (`e8 61 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 16, line 65: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6356e149f <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e14a1     <main.main_Pop_Regi…
  rbx 0x7ff6356e7040     140695435112512        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x1122334455667788
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x0000000000000001    0x00007ff6356e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 24 (in hex `0x18`).
- **Registers:**  `rax` was `0x18` and is now `0x0`. `rip` was `0x7ff6356e149f` and is now `0x7ff6356e14a1`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 16, line 66: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6356e14a1 <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e14a5     <main.main_Pop_Regi…
  rbx 0x7ff6356e7040     140695435112512        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6356e10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6356e14b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 40 = 6291080 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe88`. `rip` was `0x7ff6356e14a1` and is now `0x7ff6356e14a5`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 16 of 16, line 67: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6356e14a5 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6356e10c9     <__tmainCRTStartup+…
  rbx 0x7ff6356e7040     140695435112512        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa70           6290032                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7fded0           8380112                es     0x2b               43
  rbp 0x7ff6356e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7fde50           8379984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6356e14b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/63xb 0x7ff6356e3000
0x7ff6356e3000 <__data_start__>:    0x88    0x77    0x66    0x55    0x44    0x33    0x22    0x11
0x7ff6356e3008 <Text_Byte>:    0x62    0x79    0x74    0x65    0x20    0x20    0x20    0x25
0x7ff6356e3010 <Text_Byte+8>:    0x30    0x32    0x58    0x0a    0x00    0x77    0x6f    0x72
0x7ff6356e3018 <Text_Word+3>:    0x64    0x20    0x20    0x20    0x25    0x30    0x34    0x58
0x7ff6356e3020 <Text_Word+11>:    0x0a    0x00    0x64    0x77    0x6f    0x72    0x64    0x20
0x7ff6356e3028 <Text_Dword+6>:    0x20    0x25    0x30    0x38    0x58    0x0a    0x00    0x71
0x7ff6356e3030 <Text_Qword+1>:    0x77    0x6f    0x72    0x64    0x20    0x20    0x25    0x30
0x7ff6356e3038 <Text_Qword+9>:    0x31    0x36    0x6c    0x6c    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6356e10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6356e14a5` and is now `0x7ff6356e10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 6e 35 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `health.asm`: the source code

```nasm
;
; FILE: health.asm
;
; DESCRIPTION:
; Keeps the health of a player in memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

DAMAGE                        equ 35                            ; what one hit costs

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Health:
  dd        100                                                 ; health at the start
Text:
  db        "health %d  hits %d", 10, 0                         ; line for both numbers

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Hits:
  resd      1                                                   ; number of hits, 0 at the start

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads, changes and stores numbers in memory.
;
; @details The first hit goes through a register, the second one works in memory directly.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_First:
  mov       eax, [Health]                                       ; load the health
  sub       eax, DAMAGE                                         ; subtract the damage
  mov       [Health], eax                                       ; store the new health
  add       dword [Hits], 1                                     ; count the hit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Health]                                       ; load the health
  mov       r8d, [Hits]                                         ; load the hits
  call      printf                                              ; show it
.main_Second:
  sub       dword [Health], DAMAGE                              ; subtract in memory
  inc       dword [Hits]                                        ; count the hit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Health]                                       ; load the health
  mov       r8d, [Hits]                                         ; load the hits
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                 | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `DAMAGE equ 35`                 | It gives a number a name: `DAMAGE` means `35` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Health:`                       | A name for the memory that follows. In the code, `Health` is the address of its first byte, and `[Health]` is what lies there. |
| 26       | `dd 100`                        | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                         | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "health %d hits %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .bss`                  | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 35       | `Hits:`                         | A name for the memory that follows. In the code, `Hits` is the address of its first byte, and `[Hits]` is what lies there. |
| 36       | `resd 1`                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 42       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 52       | `main:`                         | The function `main` begins here. What it does: Loads, changes and stores numbers in memory. |
| 53       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 54       | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 55       | `.main_First:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_First`. |
| 56       | `mov eax, [Health]`             | It goes to the memory at the place that is called `Health`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 57       | `sub eax, DAMAGE`               | It subtracts the number `DAMAGE` (that is 35) from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 58       | `mov [Health], eax`             | It copies the number in `eax` into the memory at the place that is called `Health` (4 bytes). The old number there is gone. No flag changes. |
| 59       | `add dword [Hits], 1`           | It adds the number 1 to the memory at the place that is called `Hits` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 60       | `lea rcx, [Text]`               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `mov edx, [Health]`             | It goes to the memory at the place that is called `Health`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 62       | `mov r8d, [Hits]`               | It goes to the memory at the place that is called `Hits`, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 63       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 64       | `.main_Second:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Second`. |
| 65       | `sub dword [Health], DAMAGE`    | It subtracts the number `DAMAGE` (that is 35) from the memory at the place that is called `Health` (4 bytes). The difference stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 66       | `inc dword [Hits]`              | It adds 1 to the memory at the place that is called `Hits` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 67       | `lea rcx, [Text]`               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `mov edx, [Health]`             | It goes to the memory at the place that is called `Health`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 69       | `mov r8d, [Hits]`               | It goes to the memory at the place that is called `Hits`, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 70       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 71       | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 72       | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 73       | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 74       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `health` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK024
PS> nasm -f win64 health.asm
PS> gcc health.obj -o health.exe
PS> gdb -q .\health.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7260d1450 in main ()
(gdb) x/i $rip
=> 0x7ff7260d1450 <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 24 health
```

The other steps follow in [Week 25a](../WEEK025/WEEK025a.md).

---

## More Programs

The extra book [19-data.pdf](../textbook/steps/19-data.pdf) shows the steps of the other programs of this chapter, too: `broken` (4), `fixed` (5), `gaps` (3), `order` (5), `player` (9), `swap` (6), `trace` (9).

[Back to Week 24](WEEK024.md)
