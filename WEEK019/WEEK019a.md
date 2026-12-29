# Week 19a: Every Line and Every Step in GDB

This is the second notebook of [Week 19](WEEK019.md), *Adding and Subtracting: add, sub, inc, dec and neg*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `wrap.asm`: the source code

```nasm
;
; FILE: wrap.asm
;
; DESCRIPTION:
; Lets a byte and a dword run over their end.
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
  db        "255 + 1 in a byte   %u", 10, 0                     ; line for the byte
Text_Dword:
  db        "0 - 1 in a dword    %u", 10, 0                     ; line for the dword

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 1 to the largest byte and subtracts 1 from 0.
;
; @details Both numbers run in a circle.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Byte:
  mov       ebx, 255                                            ; load the largest byte
  add       bl, 1                                               ; add 1, but only in the byte
  lea       rcx, [Text_Byte]                                    ; load address of the line
  movzx     edx, bl                                             ; load the byte
  call      printf                                              ; show it
.main_Dword:
  xor       ebx, ebx                                            ; load 0
  sub       ebx, 1                                              ; go one step below 0
  lea       rcx, [Text_Dword]                                   ; load address of the line
  mov       edx, ebx                                            ; load the dword
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                           | **What it does**                                             |
| -------- | ---------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                      | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                    | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                      | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                    | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text_Byte:`                       | A name for the memory that follows. In the code, `Text_Byte` is the address of its first byte, and `[Text_Byte]` is what lies there. |
| 24       | `db "255 + 1 in a byte %u", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 25       | `Text_Dword:`                      | A name for the memory that follows. In the code, `Text_Dword` is the address of its first byte, and `[Text_Dword]` is what lies there. |
| 26       | `db "0 - 1 in a dword %u", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`                    | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `main:`                            | The function `main` begins here. What it does: Adds 1 to the largest byte and subtracts 1 from 0. |
| 43       | `.main_Push_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 44       | `push rbx`                         | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 45       | `sub rsp, 32`                      | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 46       | `.main_Byte:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Byte`. |
| 47       | `mov ebx, 255`                     | It puts the number 255 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 48       | `add bl, 1`                        | It adds the number 1 to `bl` (1 byte). The sum stays in `bl`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 49       | `lea rcx, [Text_Byte]`             | It works out the address of `Text_Byte` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 50       | `movzx edx, bl`                    | It copies the number in `bl` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 51       | `call printf`                      | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 52       | `.main_Dword:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Dword`. |
| 53       | `xor ebx, ebx`                     | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 54       | `sub ebx, 1`                       | It subtracts the number 1 from `ebx` (4 bytes). The difference stays in `ebx`. Writing to `ebx` sets the upper half of `rbx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 55       | `lea rcx, [Text_Dword]`            | It works out the address of `Text_Dword` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `mov edx, ebx`                     | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 57       | `call printf`                      | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 58       | `.main_Pop_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 59       | `xor eax, eax`                     | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 60       | `add rsp, 32`                      | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 61       | `pop rbx`                          | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 62       | `ret`                              | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `wrap` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK019
PS> nasm -f win64 wrap.asm
PS> gcc wrap.obj -o wrap.exe
PS> gdb -q .\wrap.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7cad71450 in main ()
(gdb) x/i $rip
=> 0x7ff7cad71450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 19 wrap
```

#### Step 1 of 16, line 44: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7cad71450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7cad77170     140702236766576        r8  0x757190           7696784              * rip    0x7ff7cad71451     <main+1>
  rbx 0x7ff7cad77040     140702236766272        r9  0x753618           7681560                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xee99676dac0      16396414540480         cs     0x33               51
  rdx 0x74af90           7647120                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7cad71490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7cad77040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7cad71450` and is now `0x7ff7cad71451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 d7 ca f7 7f 00 00`. As a number that is `0x7ff7cad77040`.

#### Step 2 of 16, line 45: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7cad71451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7cad77170     140702236766576        r8  0x757190           7696784              * rip    0x7ff7cad71455     <main.main_Byte>
  rbx 0x7ff7cad77040     140702236766272        r9  0x753618           7681560                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xee99676dac0      16396414540480         cs     0x33               51
  rdx 0x74af90           7647120                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7cad77040
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff7cad71451` and is now `0x7ff7cad71455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 16, line 47: `mov ebx, 255`

*load the largest byte*

```text
(gdb) x/i $rip
=> 0x7ff7cad71455 <main.main_Byte>:    mov    ebx,0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ff7cad77170     140702236766576        r8  0x757190           7696784              * rip    0x7ff7cad7145a     <main.main_Byte+5>
* rbx 0xff               255                    r9  0x753618           7681560                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xee99676dac0      16396414540480         cs     0x33               51
  rdx 0x74af90           7647120                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7cad77040
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** It puts the number 255 (in hex `0xff`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0xcad77040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff7cad77040` and is now `0xff`. `rip` was `0x7ff7cad71455` and is now `0x7ff7cad7145a`. The instruction is 5 bytes long (`bb ff 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 16, line 48: `add bl, 1`

*add 1, but only in the byte*

```text
(gdb) x/i $rip
=> 0x7ff7cad7145a <main.main_Byte+5>:    add    bl,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ff7cad77170     140702236766576        r8  0x757190           7696784              * rip    0x7ff7cad7145d     <main.main_Byte+8>
* rbx 0x0                0                      r9  0x753618           7681560              * eflags 0x257              [ CF PF AF ZF IF ]
  rcx 0x1                1                      r10 0xee99676dac0      16396414540480         cs     0x33               51
  rdx 0x74af90           7647120                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7cad77040
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** `bl` held `0xff` (with a sign that is -1). The processor calculates -1 + 1 = 0 and puts the result into `bl`.
- **Registers:**  `rbx` was `0xff` and is now `0x0`. `rip` was `0x7ff7cad7145a` and is now `0x7ff7cad7145d`. The instruction is 3 bytes long (`80 c3 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 16, line 49: `lea rcx, [Text_Byte]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7cad7145d <main.main_Byte+8>:    lea    rcx,[rip+0x1b9c]        # 0x7ff7cad73000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7cad77170     140702236766576        r8  0x757190           7696784              * rip    0x7ff7cad71464     <main.main_Byte+15>
  rbx 0x0                0                      r9  0x753618           7681560                eflags 0x257              [ CF PF AF ZF IF ]
* rcx 0x7ff7cad73000     140702236749824        r10 0xee99676dac0      16396414540480         cs     0x33               51
  rdx 0x74af90           7647120                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7cad77040
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7cad73000` goes into `rcx`. This is the address of `Text_Byte`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7cad73000`. `rip` was `0x7ff7cad7145d` and is now `0x7ff7cad71464`. The instruction is 7 bytes long (`48 8d 0d 9c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 16, line 50: `movzx edx, bl`

*load the byte*

```text
(gdb) x/i $rip
=> 0x7ff7cad71464 <main.main_Byte+15>:    movzx  edx,bl
(gdb) stepi
(gdb) info registers
  rax 0x7ff7cad77170     140702236766576        r8  0x757190           7696784              * rip    0x7ff7cad71467     <main.main_Byte+18>
  rbx 0x0                0                      r9  0x753618           7681560                eflags 0x257              [ CF PF AF ZF IF ]
  rcx 0x7ff7cad73000     140702236749824        r10 0xee99676dac0      16396414540480         cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7cad77040
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** It takes the small number `0` from `bl` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rdx` was `0x74af90` and is now `0x0`. `rip` was `0x7ff7cad71464` and is now `0x7ff7cad71467`. The instruction is 3 bytes long (`0f b6 d3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 16, line 51: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7cad71467 <main.main_Byte+18>:    call   0x7ff7cad725e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x16               22                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7cad7146c     <main.main_Dword>
  rbx 0x0                0                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000757190    0x0000000000753618
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7cad77170` and is now `0x16`. `rcx` was `0x7ff7cad73000` and is now `0x5ffdb0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x757190` and is now `0x7ffffffffffffffc`. `r9` was `0x753618` and is now `0x2042`. `r10` was `0xee99676dac0` and is now `0x5ffa7f`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7cad71467` and is now `0x7ff7cad7146c`. The instruction is 5 bytes long (`e8 74 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** **`AF=0`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 16, line 53: `xor ebx, ebx`

*load 0*

```text
(gdb) x/i $rip
=> 0x7ff7cad7146c <main.main_Dword>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7cad7146e     <main.main_Dword+2>
  rbx 0x0                0                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000757190    0x0000000000753618
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff7cad7146c` and is now `0x7ff7cad7146e`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 16, line 54: `sub ebx, 1`

*go one step below 0*

```text
(gdb) x/i $rip
=> 0x7ff7cad7146e <main.main_Dword+2>:    sub    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7cad71471     <main.main_Dword+5>
* rbx 0xffffffff         4294967295             r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000757190    0x0000000000753618
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** `ebx` held `0`. The processor calculates 0 − 1 = -1 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x0` and is now `0xffffffff`. `rip` was `0x7ff7cad7146e` and is now `0x7ff7cad71471`. The instruction is 3 bytes long (`83 eb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 16, line 55: `lea rcx, [Text_Dword]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7cad71471 <main.main_Dword+5>:    lea    rcx,[rip+0x1ba0]        # 0x7ff7cad73018 <Text_Dword>
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7cad71478     <main.main_Dword+12>
  rbx 0xffffffff         4294967295             r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff7cad73018     140702236749848        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000757190    0x0000000000753618
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7cad73018` goes into `rcx`. This is the address of `Text_Dword`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7cad73018`. `rip` was `0x7ff7cad71471` and is now `0x7ff7cad71478`. The instruction is 7 bytes long (`48 8d 0d a0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 16, line 56: `mov edx, ebx`

*load the dword*

```text
(gdb) x/i $rip
=> 0x7ff7cad71478 <main.main_Dword+12>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7cad7147a     <main.main_Dword+14>
  rbx 0xffffffff         4294967295             r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7cad73018     140702236749848        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0xffffffff         4294967295             r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000757190    0x0000000000753618
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0xffffffff` (with a sign that is -1). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xffffffff`. `rip` was `0x7ff7cad71478` and is now `0x7ff7cad7147a`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 16, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7cad7147a <main.main_Dword+14>:    call   0x7ff7cad725e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x1f               31                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7cad7147f     <main.main_Pop_Regi…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa76           6290038                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000ffffffff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 31 (in hex `0x1f`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x16` and is now `0x1f`. `rcx` was `0x7ff7cad73018` and is now `0x5ffdb0`. `rdx` was `0xffffffff` and is now `0x10000`. `r10` was `0x5ffa7f` and is now `0x5ffa76`. `rip` was `0x7ff7cad7147a` and is now `0x7ff7cad7147f`. The instruction is 5 bytes long (`e8 61 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 16, line 59: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7cad7147f <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7cad71481     <main.main_Pop_Regi…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa76           6290038                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000ffffffff
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 31 (in hex `0x1f`).
- **Registers:**  `rax` was `0x1f` and is now `0x0`. `rip` was `0x7ff7cad7147f` and is now `0x7ff7cad71481`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 16, line 60: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7cad71481 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7cad71485     <main.main_Pop_Regi…
  rbx 0xffffffff         4294967295             r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa76           6290038                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7cad77040    0x00007ff7cad710c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7cad71490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff7cad71481` and is now `0x7ff7cad71485`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 15 of 16, line 61: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7cad71485 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7cad71486     <main.main_Pop_Regi…
* rbx 0x7ff7cad77040     140702236766272        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa76           6290038                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7cad710c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7cad71490    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7cad77040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xffffffff` and is now `0x7ff7cad77040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7cad71485` and is now `0x7ff7cad71486`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 d7 ca f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 16, line 62: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7cad71486 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7cad710c9     <__tmainCRTStartup+…
  rbx 0x7ff7cad77040     140702236766272        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa76           6290038                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x74af90           7647120                es     0x2b               43
  rbp 0x7ff7cad77048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x74de40           7659072                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7cad71490
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/48xb 0x7ff7cad73000
0x7ff7cad73000 <__data_start__>:    0x32    0x35    0x35    0x20    0x2b    0x20    0x31    0x20
0x7ff7cad73008 <__data_start__+8>:    0x69    0x6e    0x20    0x61    0x20    0x62    0x79    0x74
0x7ff7cad73010 <__data_start__+16>:    0x65    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
0x7ff7cad73018 <Text_Dword>:    0x30    0x20    0x2d    0x20    0x31    0x20    0x69    0x6e
0x7ff7cad73020 <Text_Dword+8>:    0x20    0x61    0x20    0x64    0x77    0x6f    0x72    0x64
0x7ff7cad73028 <Text_Dword+16>:    0x20    0x20    0x20    0x20    0x25    0x75    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7cad710c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7cad71486` and is now `0x7ff7cad710c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 d7 ca f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `score.asm`: the source code

```nasm
;
; FILE: score.asm
;
; DESCRIPTION:
; Counts the points of a player.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

START                         equ 100                           ; points at the start
ENEMY                         equ 250                           ; points for an enemy
DAMAGE                        equ 30                            ; points that are lost

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "score %d", 10, 0                                   ; line for the points

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds and subtracts points.
;
; @details ebx holds the points all the time.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, START                                          ; begin with the first points
.main_Add:
  add       ebx, ENEMY                                          ; an enemy is defeated
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the points
  call      printf                                              ; show it
.main_Subtract:
  sub       ebx, DAMAGE                                         ; the player is hit
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the points
  call      printf                                              ; show it
.main_One:
  inc       ebx                                                 ; one more point
  inc       ebx                                                 ; and another one
  dec       ebx                                                 ; one point less
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the points
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                | **What it does**                                             |
| -------- | ----------------------- | ------------------------------------------------------------ |
| 12       | `default rel`           | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`         | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`           | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `START equ 100`         | It gives a number a name: `START` means `100` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `ENEMY equ 250`         | It gives a number a name: `ENEMY` means `250` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `DAMAGE equ 30`         | It gives a number a name: `DAMAGE` means `30` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`         | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Text:`                 | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "score %d", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`         | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                 | The function `main` begins here. What it does: Adds and subtracts points. |
| 45       | `.main_Push_Registers:` | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `push rbx`              | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `sub rsp, 32`           | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 48       | `mov ebx, START`        | It puts the number `START` (that is 100) into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 49       | `.main_Add:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Add`. |
| 50       | `add ebx, ENEMY`        | It adds the number `ENEMY` (that is 250) to `ebx` (4 bytes). The sum stays in `ebx`. Writing to `ebx` sets the upper half of `rbx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 51       | `lea rcx, [Text]`       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 52       | `mov edx, ebx`          | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 53       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 54       | `.main_Subtract:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Subtract`. |
| 55       | `sub ebx, DAMAGE`       | It subtracts the number `DAMAGE` (that is 30) from `ebx` (4 bytes). The difference stays in `ebx`. Writing to `ebx` sets the upper half of `rbx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 56       | `lea rcx, [Text]`       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `mov edx, ebx`          | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 58       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 59       | `.main_One:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_One`. |
| 60       | `inc ebx`               | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 61       | `inc ebx`               | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 62       | `dec ebx`               | It subtracts 1 from `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 63       | `lea rcx, [Text]`       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `mov edx, ebx`          | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 65       | `call printf`           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 66       | `.main_Pop_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 67       | `xor eax, eax`          | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 68       | `add rsp, 32`           | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 69       | `pop rbx`               | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 70       | `ret`                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `score` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK019
PS> nasm -f win64 score.asm
PS> gcc score.obj -o score.exe
PS> gdb -q .\score.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7729e1450 in main ()
(gdb) x/i $rip
=> 0x7ff7729e1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 19 score
```

#### Step 1 of 21, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7729e1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7729e7170     140700756636016        r8  0x6c71a0           7106976              * rip    0x7ff7729e1451     <main+1>
  rbx 0x7ff7729e7040     140700756635712        r9  0x6c3698           7091864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb8ea5d30d768     203316725340008        cs     0x33               51
  rdx 0x6bded0           7069392                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7729e14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7729e7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7729e1450` and is now `0x7ff7729e1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 9e 72 f7 7f 00 00`. As a number that is `0x7ff7729e7040`.

#### Step 2 of 21, line 47: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7729e1451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7729e7170     140700756636016        r8  0x6c71a0           7106976              * rip    0x7ff7729e1455     <main+5>
  rbx 0x7ff7729e7040     140700756635712        r9  0x6c3698           7091864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb8ea5d30d768     203316725340008        cs     0x33               51
  rdx 0x6bded0           7069392                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7729e7040
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff7729e1451` and is now `0x7ff7729e1455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 21, line 48: `mov ebx, START`

*begin with the first points*

```text
(gdb) x/i $rip
=> 0x7ff7729e1455 <main+5>:    mov    ebx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x7ff7729e7170     140700756636016        r8  0x6c71a0           7106976              * rip    0x7ff7729e145a     <main.main_Add>
* rbx 0x64               100                    r9  0x6c3698           7091864                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xb8ea5d30d768     203316725340008        cs     0x33               51
  rdx 0x6bded0           7069392                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7729e7040
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It puts the number 100 (in hex `0x64`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0x729e7040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff7729e7040` and is now `0x64`. `rip` was `0x7ff7729e1455` and is now `0x7ff7729e145a`. The instruction is 5 bytes long (`bb 64 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 21, line 50: `add ebx, ENEMY`

*an enemy is defeated*

```text
(gdb) x/i $rip
=> 0x7ff7729e145a <main.main_Add>:    add    ebx,0xfa
(gdb) stepi
(gdb) info registers
  rax 0x7ff7729e7170     140700756636016        r8  0x6c71a0           7106976              * rip    0x7ff7729e1460     <main.main_Add+6>
* rbx 0x15e              350                    r9  0x6c3698           7091864              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xb8ea5d30d768     203316725340008        cs     0x33               51
  rdx 0x6bded0           7069392                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7729e7040
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held 100 (in hex `0x64`). The processor calculates 100 + 250 = 350 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x64` and is now `0x15e`. `rip` was `0x7ff7729e145a` and is now `0x7ff7729e1460`. The instruction is 6 bytes long (`81 c3 fa 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 21, line 51: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7729e1460 <main.main_Add+6>:    lea    rcx,[rip+0x1b99]        # 0x7ff7729e3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7729e7170     140700756636016        r8  0x6c71a0           7106976              * rip    0x7ff7729e1467     <main.main_Add+13>
  rbx 0x15e              350                    r9  0x6c3698           7091864                eflags 0x202              [ IF ]
* rcx 0x7ff7729e3000     140700756619264        r10 0xb8ea5d30d768     203316725340008        cs     0x33               51
  rdx 0x6bded0           7069392                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7729e7040
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7729e3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7729e3000`. `rip` was `0x7ff7729e1460` and is now `0x7ff7729e1467`. The instruction is 7 bytes long (`48 8d 0d 99 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 21, line 52: `mov edx, ebx`

*load the points*

```text
(gdb) x/i $rip
=> 0x7ff7729e1467 <main.main_Add+13>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7729e7170     140700756636016        r8  0x6c71a0           7106976              * rip    0x7ff7729e1469     <main.main_Add+15>
  rbx 0x15e              350                    r9  0x6c3698           7091864                eflags 0x202              [ IF ]
  rcx 0x7ff7729e3000     140700756619264        r10 0xb8ea5d30d768     203316725340008        cs     0x33               51
* rdx 0x15e              350                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7729e7040
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 350 (in hex `0x15e`). Before, `edx` held `0x6bded0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6bded0` and is now `0x15e`. `rip` was `0x7ff7729e1467` and is now `0x7ff7729e1469`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 21, line 53: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7729e1469 <main.main_Add+15>:    call   0x7ff7729e25e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e146e     <main.main_Subtract>
  rbx 0x15e              350                  * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000015e
0x5ffe70:    0x00000000006c71a0    0x00000000006c3698
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7729e7170` and is now `0xa`. `rcx` was `0x7ff7729e3000` and is now `0x5ffdb0`. `rdx` was `0x15e` and is now `0x10000`. `r8` was `0x6c71a0` and is now `0x7ffffffffffffffc`. `r9` was `0x6c3698` and is now `0x2042`. `r10` was `0xb8ea5d30d768` and is now `0x5ffa7d`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff7729e1469` and is now `0x7ff7729e146e`. The instruction is 5 bytes long (`e8 72 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 21, line 55: `sub ebx, DAMAGE`

*the player is hit*

```text
(gdb) x/i $rip
=> 0x7ff7729e146e <main.main_Subtract>:    sub    ebx,0x1e
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e1471     <main.main_Subtract…
* rbx 0x140              320                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000015e
0x5ffe70:    0x00000000006c71a0    0x00000000006c3698
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held 350 (in hex `0x15e`). The processor calculates 350 − 30 = 320 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x15e` and is now `0x140`. `rip` was `0x7ff7729e146e` and is now `0x7ff7729e1471`. The instruction is 3 bytes long (`83 eb 1e`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 21, line 56: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7729e1471 <main.main_Subtract+3>:    lea    rcx,[rip+0x1b88]        # 0x7ff7729e3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e1478     <main.main_Subtract…
  rbx 0x140              320                    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff7729e3000     140700756619264        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000015e
0x5ffe70:    0x00000000006c71a0    0x00000000006c3698
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7729e3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7729e3000`. `rip` was `0x7ff7729e1471` and is now `0x7ff7729e1478`. The instruction is 7 bytes long (`48 8d 0d 88 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 21, line 57: `mov edx, ebx`

*load the points*

```text
(gdb) x/i $rip
=> 0x7ff7729e1478 <main.main_Subtract+10>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e147a     <main.main_Subtract…
  rbx 0x140              320                    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff7729e3000     140700756619264        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x140              320                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000015e
0x5ffe70:    0x00000000006c71a0    0x00000000006c3698
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 320 (in hex `0x140`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x140`. `rip` was `0x7ff7729e1478` and is now `0x7ff7729e147a`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 21, line 58: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7729e147a <main.main_Subtract+12>:    call   0x7ff7729e25e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e147f     <main.main_One>
  rbx 0x140              320                    r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000140
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7729e3000` and is now `0x5ffdb0`. `rdx` was `0x140` and is now `0x10000`. `rip` was `0x7ff7729e147a` and is now `0x7ff7729e147f`. The instruction is 5 bytes long (`e8 61 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 21, line 60: `inc ebx`

*one more point*

```text
(gdb) x/i $rip
=> 0x7ff7729e147f <main.main_One>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e1481     <main.main_One+2>
* rbx 0x141              321                    r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000140
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held 320 (in hex `0x140`). `inc` adds 1, and now it holds 321 (in hex `0x141`).
- **Registers:**  `rbx` was `0x140` and is now `0x141`. `rip` was `0x7ff7729e147f` and is now `0x7ff7729e1481`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 21, line 61: `inc ebx`

*and another one*

```text
(gdb) x/i $rip
=> 0x7ff7729e1481 <main.main_One+2>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e1483     <main.main_One+4>
* rbx 0x142              322                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000140
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held 321 (in hex `0x141`). `inc` adds 1, and now it holds 322 (in hex `0x142`).
- **Registers:**  `rbx` was `0x141` and is now `0x142`. `rip` was `0x7ff7729e1481` and is now `0x7ff7729e1483`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 21, line 62: `dec ebx`

*one point less*

```text
(gdb) x/i $rip
=> 0x7ff7729e1483 <main.main_One+4>:    dec    ebx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e1485     <main.main_One+6>
* rbx 0x141              321                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000140
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `ebx` held 322 (in hex `0x142`). `dec` subtracts 1, and now it holds 321 (in hex `0x141`).
- **Registers:**  `rbx` was `0x142` and is now `0x141`. `rip` was `0x7ff7729e1483` and is now `0x7ff7729e1485`. The instruction is 2 bytes long (`ff cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 21, line 63: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7729e1485 <main.main_One+6>:    lea    rcx,[rip+0x1b74]        # 0x7ff7729e3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e148c     <main.main_One+13>
  rbx 0x141              321                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff7729e3000     140700756619264        r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000140
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7729e3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff7729e3000`. `rip` was `0x7ff7729e1485` and is now `0x7ff7729e148c`. The instruction is 7 bytes long (`48 8d 0d 74 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 21, line 64: `mov edx, ebx`

*load the points*

```text
(gdb) x/i $rip
=> 0x7ff7729e148c <main.main_One+13>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e148e     <main.main_One+15>
  rbx 0x141              321                    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff7729e3000     140700756619264        r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x141              321                    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000140
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 321 (in hex `0x141`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x141`. `rip` was `0x7ff7729e148c` and is now `0x7ff7729e148e`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 21, line 65: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7729e148e <main.main_One+15>:    call   0x7ff7729e25e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e1493     <main.main_Pop_Regi…
  rbx 0x141              321                    r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000141
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7729e3000` and is now `0x5ffdb0`. `rdx` was `0x141` and is now `0x10000`. `rip` was `0x7ff7729e148e` and is now `0x7ff7729e1493`. The instruction is 5 bytes long (`e8 4d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 21, line 67: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7729e1493 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e1495     <main.main_Pop_Regi…
  rbx 0x141              321                    r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000141
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x7ff7729e1493` and is now `0x7ff7729e1495`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 21, line 68: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7729e1495 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e1499     <main.main_Pop_Regi…
  rbx 0x141              321                    r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7729e7040    0x00007ff7729e10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7729e14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff7729e1495` and is now `0x7ff7729e1499`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 20 of 21, line 69: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7729e1499 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e149a     <main.main_Pop_Regi…
* rbx 0x7ff7729e7040     140700756635712        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7729e10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7729e14a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7729e7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x141` and is now `0x7ff7729e7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7729e1499` and is now `0x7ff7729e149a`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 9e 72 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 21 of 21, line 70: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7729e149a <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7729e10c9     <__tmainCRTStartup+…
  rbx 0x7ff7729e7040     140700756635712        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7d           6290045                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6bded0           7069392                es     0x2b               43
  rbp 0x7ff7729e7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6bde50           7069264                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7729e14a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/10xb 0x7ff7729e3000
0x7ff7729e3000 <__data_start__>:    0x73    0x63    0x6f    0x72    0x65    0x20    0x25    0x64
0x7ff7729e3008 <__data_start__+8>:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7729e10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7729e149a` and is now `0x7ff7729e10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 9e 72 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [15-add.pdf](../textbook/steps/15-add.pdf) shows the steps of the other programs of this chapter, too: `broken` (5), `coins` (7), `fence` (4), `fixed` (5), `gaps` (6), `order` (5), `seven` (7), `march` (6), `trace` (9).

[Back to Week 19](WEEK019.md)
