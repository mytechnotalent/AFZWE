# Week 9a: Every Line and Every Step in GDB

This is the second notebook of [Week 9](WEEK009.md), *Memory: Addresses, Bytes and Little-Endian Order*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `bytes.asm`: the source code

```nasm
;
; FILE: bytes.asm
;
; DESCRIPTION:
; Shows in which order the bytes of a number lie in memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

BYTES                         equ 4                             ; bytes in the number

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Number:
  dd        0x12345678                                          ; a number with four bytes
Text:
  db        "Number + %d holds %02X", 10, 0                     ; line for one byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows four bytes of memory.
;
; @details rbx counts from byte 0 to byte 3.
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
  lea       rax, [Number]                                       ; load address of the number
  movzx     r8d, byte [rax+rbx]                                 ; load one byte
  mov       edx, ebx                                            ; load its place
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show both
  inc       ebx                                                 ; go to the next byte
  cmp       ebx, BYTES                                          ; compare with the end
  jne       .main_Next                                          ; repeat for all bytes
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                             | **What it does**                                             |
| -------- | ------------------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`                        | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                      | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                        | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `BYTES equ 4`                        | It gives a number a name: `BYTES` means `4` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                      | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Number:`                            | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 26       | `dd 0x12345678`                      | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                              | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "Number + %d holds %02X", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                      | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                              | The function `main` begins here. What it does: Shows four bytes of memory. |
| 45       | `.main_Push_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `push rbx`                           | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `sub rsp, 32`                        | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 48       | `xor ebx, ebx`                       | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 49       | `.main_Next:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 50       | `lea rax, [Number]`                  | It works out the address of `Number` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 51       | `movzx r8d, byte [rax+rbx]`          | It copies the number in memory at the address in `rax` plus `rbx` (1 byte) into the larger register `r8d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 52       | `mov edx, ebx`                       | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 53       | `lea rcx, [Text]`                    | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `call printf`                        | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 55       | `inc ebx`                            | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 56       | `cmp ebx, BYTES`                     | It compares the number in `ebx` (4 bytes) with the number `BYTES` (that is 4). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 57       | `jne .main_Next`                     | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 58       | `.main_Pop_Registers:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 59       | `xor eax, eax`                       | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 60       | `add rsp, 32`                        | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 61       | `pop rbx`                            | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 62       | `ret`                                | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `bytes` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK009
PS> nasm -f win64 bytes.asm
PS> gcc bytes.obj -o bytes.exe
PS> gdb -q .\bytes.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff68be61450 in main ()
(gdb) x/i $rip
=> 0x7ff68be61450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 9 bytes
```

#### Step 1 of 39, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff68be61450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be67170     140696885817712        r8  0x7f71e0           8352224              * rip    0x7ff68be61451     <main+1>
  rbx 0x7ff68be67040     140696885817408        r9  0x7f36f8           8337144                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x723cf570e        30665561870            cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff68be61480
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff68be67040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff68be61450` and is now `0x7ff68be61451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 e6 8b f6 7f 00 00`. As a number that is `0x7ff68be67040`.

#### Step 2 of 39, line 47: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff68be61451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be67170     140696885817712        r8  0x7f71e0           8352224              * rip    0x7ff68be61455     <main+5>
  rbx 0x7ff68be67040     140696885817408        r9  0x7f36f8           8337144                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x723cf570e        30665561870            cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff68be67040
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff68be61451` and is now `0x7ff68be61455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 39, line 48: `xor ebx, ebx`

*begin with byte 0*

```text
(gdb) x/i $rip
=> 0x7ff68be61455 <main+5>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be67170     140696885817712        r8  0x7f71e0           8352224              * rip    0x7ff68be61457     <main.main_Next>
* rbx 0x0                0                      r9  0x7f36f8           8337144              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x723cf570e        30665561870            cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff68be67040
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0x8be67040`.
- **Registers:**  `rbx` was `0x7ff68be67040` and is now `0x0`. `rip` was `0x7ff68be61455` and is now `0x7ff68be61457`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 39, line 50: `lea rax, [Number]`

*load address of the number*

```text
(gdb) x/i $rip
=> 0x7ff68be61457 <main.main_Next>:    lea    rax,[rip+0x1ba2]        # 0x7ff68be63000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff68be63000     140696885800960        r8  0x7f71e0           8352224              * rip    0x7ff68be6145e     <main.main_Next+7>
  rbx 0x0                0                      r9  0x7f36f8           8337144                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x723cf570e        30665561870            cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff68be67040
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff68be63000` goes into `rax`. This is the address of `Number`.
- **Registers:**  `rax` was `0x7ff68be67170` and is now `0x7ff68be63000`. `rip` was `0x7ff68be61457` and is now `0x7ff68be6145e`. The instruction is 7 bytes long (`48 8d 05 a2 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 39, line 51: `movzx r8d, byte [rax+rbx]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff68be6145e <main.main_Next+7>:    movzx  r8d,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be63000     140696885800960      * r8  0x78               120                  * rip    0x7ff68be61463     <main.main_Next+12>
  rbx 0x0                0                      r9  0x7f36f8           8337144                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x723cf570e        30665561870            cs     0x33               51
  rdx 0x7edef0           8314608                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff68be67040
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff68be63000` and `rbx` holds `0`. It calculates `rax+rbx` and gets `0x7ff68be63000`. That is the place that we call `Number`. It takes the small number 120 (in hex `0x78`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is 120 (in hex `0x78`).
- **Registers:**  `r8` was `0x7f71e0` and is now `0x78`. `rip` was `0x7ff68be6145e` and is now `0x7ff68be61463`. The instruction is 5 bytes long (`44 0f b6 04 18`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff68be63000` (`Number`): `78`. The lowest byte stands first. Reading does not change them.

#### Step 6 of 39, line 52: `mov edx, ebx`

*load its place*

```text
(gdb) x/i $rip
=> 0x7ff68be61463 <main.main_Next+12>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be63000     140696885800960        r8  0x78               120                  * rip    0x7ff68be61465     <main.main_Next+14>
  rbx 0x0                0                      r9  0x7f36f8           8337144                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x723cf570e        30665561870            cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff68be67040
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0`. Before, `edx` held `0x7edef0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7edef0` and is now `0x0`. `rip` was `0x7ff68be61463` and is now `0x7ff68be61465`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 39, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff68be61465 <main.main_Next+14>:    lea    rcx,[rip+0x1b98]        # 0x7ff68be63004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be63000     140696885800960        r8  0x78               120                  * rip    0x7ff68be6146c     <main.main_Next+21>
  rbx 0x0                0                      r9  0x7f36f8           8337144                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff68be63004     140696885800964        r10 0x723cf570e        30665561870            cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff68be67040
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff68be63004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff68be63004`. `rip` was `0x7ff68be61465` and is now `0x7ff68be6146c`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 39, line 54: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff68be6146c <main.main_Next+21>:    call   0x7ff68be625c0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61471     <main.main_Next+26>
  rbx 0x0                0                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000078    0x00000000007f36f8
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff68be63000` and is now `0x14`. `rcx` was `0x7ff68be63004` and is now `0x5ffdb0`. `rdx` was `0x0` and is now `0x10000`. `r8` was `0x78` and is now `0x7ffffffffffffffc`. `r9` was `0x7f36f8` and is now `0x2042`. `r10` was `0x723cf570e` and is now `0x5ffa7e`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff68be6146c` and is now `0x7ff68be61471`. The instruction is 5 bytes long (`e8 4f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 39, line 55: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff68be61471 <main.main_Next+26>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61473     <main.main_Next+28>
* rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000078    0x00000000007f36f8
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff68be61471` and is now `0x7ff68be61473`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 39, line 56: `cmp ebx, BYTES`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff68be61473 <main.main_Next+28>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61476     <main.main_Next+31>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000078    0x00000000007f36f8
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `4`. Secretly it subtracts: 1 − 4 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff68be61473` and is now `0x7ff68be61476`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 39, line 57: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff68be61476 <main.main_Next+31>:    jne    0x7ff68be61457 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61457     <main.main_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000078    0x00000000007f36f8
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff68be61476` and is now `0x7ff68be61457`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 39, line 50: `lea rax, [Number]`

*load address of the number*

```text
(gdb) x/i $rip
=> 0x7ff68be61457 <main.main_Next>:    lea    rax,[rip+0x1ba2]        # 0x7ff68be63000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff68be63000     140696885800960        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be6145e     <main.main_Next+7>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000078    0x00000000007f36f8
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff68be63000` goes into `rax`. This is the address of `Number`.
- **Registers:**  `rax` was `0x14` and is now `0x7ff68be63000`. `rip` was `0x7ff68be61457` and is now `0x7ff68be6145e`. The instruction is 7 bytes long (`48 8d 05 a2 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 39, line 51: `movzx r8d, byte [rax+rbx]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff68be6145e <main.main_Next+7>:    movzx  r8d,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff68be63001
0x7ff68be63001 <__data_start__+1>:    0x56
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be63000     140696885800960      * r8  0x56               86                   * rip    0x7ff68be61463     <main.main_Next+12>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000078    0x00000000007f36f8
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff68be63001
0x7ff68be63001 <__data_start__+1>:    0x56
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff68be63000` and `rbx` holds `1`. It calculates `rax+rbx` and gets `0x7ff68be63001`. That is the place that we call `Number+1`. It takes the small number 86 (in hex `0x56`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is 86 (in hex `0x56`).
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x56`. `rip` was `0x7ff68be6145e` and is now `0x7ff68be61463`. The instruction is 5 bytes long (`44 0f b6 04 18`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff68be63001` (`Number+1`): `56`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 39, line 52: `mov edx, ebx`

*load its place*

```text
(gdb) x/i $rip
=> 0x7ff68be61463 <main.main_Next+12>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be63000     140696885800960        r8  0x56               86                   * rip    0x7ff68be61465     <main.main_Next+14>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000078    0x00000000007f36f8
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff68be61463` and is now `0x7ff68be61465`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 39, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff68be61465 <main.main_Next+14>:    lea    rcx,[rip+0x1b98]        # 0x7ff68be63004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be63000     140696885800960        r8  0x56               86                   * rip    0x7ff68be6146c     <main.main_Next+21>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff68be63004     140696885800964        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000078    0x00000000007f36f8
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff68be63004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff68be63004`. `rip` was `0x7ff68be61465` and is now `0x7ff68be6146c`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 39, line 54: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff68be6146c <main.main_Next+21>:    call   0x7ff68be625c0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61471     <main.main_Next+26>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000056    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff68be63000` and is now `0x14`. `rcx` was `0x7ff68be63004` and is now `0x5ffdb0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x56` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff68be6146c` and is now `0x7ff68be61471`. The instruction is 5 bytes long (`e8 4f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 39, line 55: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff68be61471 <main.main_Next+26>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61473     <main.main_Next+28>
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000056    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff68be61471` and is now `0x7ff68be61473`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 39, line 56: `cmp ebx, BYTES`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff68be61473 <main.main_Next+28>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61476     <main.main_Next+31>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000056    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `4`. Secretly it subtracts: 2 − 4 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff68be61473` and is now `0x7ff68be61476`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 39, line 57: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff68be61476 <main.main_Next+31>:    jne    0x7ff68be61457 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61457     <main.main_Next>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000056    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff68be61476` and is now `0x7ff68be61457`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 39, line 50: `lea rax, [Number]`

*load address of the number*

```text
(gdb) x/i $rip
=> 0x7ff68be61457 <main.main_Next>:    lea    rax,[rip+0x1ba2]        # 0x7ff68be63000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff68be63000     140696885800960        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be6145e     <main.main_Next+7>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000056    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff68be63000` goes into `rax`. This is the address of `Number`.
- **Registers:**  `rax` was `0x14` and is now `0x7ff68be63000`. `rip` was `0x7ff68be61457` and is now `0x7ff68be6145e`. The instruction is 7 bytes long (`48 8d 05 a2 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 39, line 51: `movzx r8d, byte [rax+rbx]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff68be6145e <main.main_Next+7>:    movzx  r8d,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff68be63002
0x7ff68be63002 <__data_start__+2>:    0x34
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be63000     140696885800960      * r8  0x34               52                   * rip    0x7ff68be61463     <main.main_Next+12>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000056    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff68be63002
0x7ff68be63002 <__data_start__+2>:    0x34
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff68be63000` and `rbx` holds `2`. It calculates `rax+rbx` and gets `0x7ff68be63002`. That is the place that we call `Number+2`. It takes the small number 52 (in hex `0x34`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is 52 (in hex `0x34`).
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x34`. `rip` was `0x7ff68be6145e` and is now `0x7ff68be61463`. The instruction is 5 bytes long (`44 0f b6 04 18`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff68be63002` (`Number+2`): `34`. The lowest byte stands first. Reading does not change them.

#### Step 22 of 39, line 52: `mov edx, ebx`

*load its place*

```text
(gdb) x/i $rip
=> 0x7ff68be61463 <main.main_Next+12>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be63000     140696885800960        r8  0x34               52                   * rip    0x7ff68be61465     <main.main_Next+14>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000056    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `2`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff68be61463` and is now `0x7ff68be61465`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 39, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff68be61465 <main.main_Next+14>:    lea    rcx,[rip+0x1b98]        # 0x7ff68be63004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be63000     140696885800960        r8  0x34               52                   * rip    0x7ff68be6146c     <main.main_Next+21>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff68be63004     140696885800964        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x2                2                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000056    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff68be63004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff68be63004`. `rip` was `0x7ff68be61465` and is now `0x7ff68be6146c`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 39, line 54: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff68be6146c <main.main_Next+21>:    call   0x7ff68be625c0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61471     <main.main_Next+26>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000034    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff68be63000` and is now `0x14`. `rcx` was `0x7ff68be63004` and is now `0x5ffdb0`. `rdx` was `0x2` and is now `0x10000`. `r8` was `0x34` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff68be6146c` and is now `0x7ff68be61471`. The instruction is 5 bytes long (`e8 4f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 39, line 55: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff68be61471 <main.main_Next+26>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61473     <main.main_Next+28>
* rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000034    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x7ff68be61471` and is now `0x7ff68be61473`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 39, line 56: `cmp ebx, BYTES`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff68be61473 <main.main_Next+28>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61476     <main.main_Next+31>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000034    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `4`. Secretly it subtracts: 3 − 4 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff68be61473` and is now `0x7ff68be61476`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 39, line 57: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff68be61476 <main.main_Next+31>:    jne    0x7ff68be61457 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61457     <main.main_Next>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000034    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff68be61476` and is now `0x7ff68be61457`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 39, line 50: `lea rax, [Number]`

*load address of the number*

```text
(gdb) x/i $rip
=> 0x7ff68be61457 <main.main_Next>:    lea    rax,[rip+0x1ba2]        # 0x7ff68be63000 <__data_start__>
(gdb) stepi
(gdb) info registers
* rax 0x7ff68be63000     140696885800960        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be6145e     <main.main_Next+7>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000034    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff68be63000` goes into `rax`. This is the address of `Number`.
- **Registers:**  `rax` was `0x14` and is now `0x7ff68be63000`. `rip` was `0x7ff68be61457` and is now `0x7ff68be6145e`. The instruction is 7 bytes long (`48 8d 05 a2 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 39, line 51: `movzx r8d, byte [rax+rbx]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x7ff68be6145e <main.main_Next+7>:    movzx  r8d,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x7ff68be63003
0x7ff68be63003 <__data_start__+3>:    0x12
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be63000     140696885800960      * r8  0x12               18                   * rip    0x7ff68be61463     <main.main_Next+12>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000034    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/1xb 0x7ff68be63003
0x7ff68be63003 <__data_start__+3>:    0x12
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff68be63000` and `rbx` holds `3`. It calculates `rax+rbx` and gets `0x7ff68be63003`. That is the place that we call `Number+3`. It takes the small number 18 (in hex `0x12`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `r8d` (4 bytes). The new upper bits are filled with 0. The result is 18 (in hex `0x12`).
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x12`. `rip` was `0x7ff68be6145e` and is now `0x7ff68be61463`. The instruction is 5 bytes long (`44 0f b6 04 18`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff68be63003` (`Number+3`): `12`. The lowest byte stands first. Reading does not change them.

#### Step 30 of 39, line 52: `mov edx, ebx`

*load its place*

```text
(gdb) x/i $rip
=> 0x7ff68be61463 <main.main_Next+12>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be63000     140696885800960        r8  0x12               18                   * rip    0x7ff68be61465     <main.main_Next+14>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000034    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `3`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3`. `rip` was `0x7ff68be61463` and is now `0x7ff68be61465`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 39, line 53: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff68be61465 <main.main_Next+14>:    lea    rcx,[rip+0x1b98]        # 0x7ff68be63004 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff68be63000     140696885800960        r8  0x12               18                   * rip    0x7ff68be6146c     <main.main_Next+21>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff68be63004     140696885800964        r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x3                3                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000002
0x5ffe70:    0x0000000000000034    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff68be63004` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff68be63004`. `rip` was `0x7ff68be61465` and is now `0x7ff68be6146c`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 39, line 54: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff68be6146c <main.main_Next+21>:    call   0x7ff68be625c0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61471     <main.main_Next+26>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000012    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff68be63000` and is now `0x14`. `rcx` was `0x7ff68be63004` and is now `0x5ffdb0`. `rdx` was `0x3` and is now `0x10000`. `r8` was `0x12` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff68be6146c` and is now `0x7ff68be61471`. The instruction is 5 bytes long (`e8 4f 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 39, line 55: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x7ff68be61471 <main.main_Next+26>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61473     <main.main_Next+28>
* rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000012    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x7ff68be61471` and is now `0x7ff68be61473`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 39, line 56: `cmp ebx, BYTES`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x7ff68be61473 <main.main_Next+28>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61476     <main.main_Next+31>
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000012    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `4`. Secretly it subtracts: 4 − 4 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff68be61473` and is now `0x7ff68be61476`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 39, line 57: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x7ff68be61476 <main.main_Next+31>:    jne    0x7ff68be61457 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be61478     <main.main_Pop_Regi…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000012    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff68be61476` and is now `0x7ff68be61478`. The instruction is 2 bytes long (`75 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 39, line 59: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff68be61478 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be6147a     <main.main_Pop_Regi…
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000003
0x5ffe70:    0x0000000000000012    0x0000000000002042
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x7ff68be61478` and is now `0x7ff68be6147a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 39, line 60: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff68be6147a <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be6147e     <main.main_Pop_Regi…
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff68be67040    0x00007ff68be610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff68be61480
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff68be6147a` and is now `0x7ff68be6147e`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 38 of 39, line 61: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff68be6147e <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be6147f     <main.main_Pop_Regi…
* rbx 0x7ff68be67040     140696885817408        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff68be610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff68be61480    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff68be67040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x4` and is now `0x7ff68be67040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff68be6147e` and is now `0x7ff68be6147f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 e6 8b f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 39 of 39, line 62: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff68be6147f <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff68be610c9     <__tmainCRTStartup+…
  rbx 0x7ff68be67040     140696885817408        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7edef0           8314608                es     0x2b               43
  rbp 0x7ff68be67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7ede70           8314480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff68be61480
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/28xb 0x7ff68be63000
0x7ff68be63000 <__data_start__>:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x7ff68be63008 <Text+4>:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x7ff68be63010 <Text+12>:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x7ff68be63018 <Text+20>:    0x32    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff68be610c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff68be6147f` and is now `0x7ff68be610c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 e6 8b f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

[Back to Week 9](WEEK009.md)
